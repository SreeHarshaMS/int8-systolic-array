// =============================================================================
// sa_top.v  --  N x N INT8 output-stationary systolic-array matrix multiplier
//
//   Computes C (N x N, ACC_W-bit) = A (N x K, int8) * B (K x N, int8)
//
//   Input protocol (one "beat" per clock, beats k = 0 .. K-1):
//     in_valid  1 for each beat
//     in_first  1 on beat 0 of a tile
//     in_last   1 on beat K-1 of a tile   (K = 1 -> first and last together)
//     a_in[i*8 +: 8] = A[i][k]   (column k of A)
//     b_in[j*8 +: 8] = B[k][j]   (row    k of B)
//
//   Output protocol: one row of C per clock
//     out_valid, out_row = i, out_data[j*ACC_W +: ACC_W] = C[i][j]
//
//   Timing (OUT_PIPE = 0):
//     latency  (first input beat .. last output row, inclusive) = K + 2N - 1
//     a new tile may start every max(K, N) cycles  (initiation interval)
//   OUT_PIPE = 1 adds one register stage after the read-out mux (+1 latency).
//   MAC_PIPE = 1 adds a product register inside every PE          (+1 latency).
//
//   Structure:
//     input regs -> row skew (row i delayed by i) / column skew (col j by j)
//     -> N x N PE grid -> per-row "done" pulses -> one-hot read-out mux
// =============================================================================
`timescale 1ns/1ps
module sa_top #(
    parameter N        = 4,
    parameter DW       = 8,
    parameter ACC_W    = 32,
    parameter DP_RST   = 1,
    parameter OUT_PIPE = 0,
    parameter MAC_PIPE = 0,
    parameter RW       = (N > 1) ? $clog2(N) : 1   // derived, do not override
) (
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 in_valid,
    input  wire                 in_first,
    input  wire                 in_last,
    input  wire [N*DW-1:0]      a_in,
    input  wire [N*DW-1:0]      b_in,
    output wire                 out_valid,
    output wire [RW-1:0]        out_row,
    output wire [N*ACC_W-1:0]   out_data
);

    // ------------------------------------------------------------------
    // 1. input registers
    // ------------------------------------------------------------------
    reg            v_r, f_r, l_r;
    reg [N*DW-1:0] a_r, b_r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            v_r <= 1'b0;
            f_r <= 1'b0;
            l_r <= 1'b0;
        end else begin
            v_r <= in_valid;
            f_r <= in_first & in_valid;
            l_r <= in_last  & in_valid;
        end
    end

    generate
        if (DP_RST) begin : g_in_rst
            always @(posedge clk or negedge rst_n)
                if (!rst_n) begin
                    a_r <= {N*DW{1'b0}};
                    b_r <= {N*DW{1'b0}};
                end else if (in_valid) begin
                    a_r <= a_in;
                    b_r <= b_in;
                end
        end else begin : g_in_nrst
            always @(posedge clk)
                if (in_valid) begin
                    a_r <= a_in;
                    b_r <= b_in;
                end
        end
    endgenerate

    // ------------------------------------------------------------------
    // 2. shared control delay line: ctl_d[d] = {v,f,l} delayed by d cycles
    // ------------------------------------------------------------------
    wire [2:0] ctl_d [0:N-1];
    assign ctl_d[0] = {v_r, f_r, l_r};

    genvar d;
    generate
        for (d = 1; d < N; d = d + 1) begin : g_ctl
            reg [2:0] q;
            always @(posedge clk or negedge rst_n)
                if (!rst_n) q <= 3'b000;
                else        q <= ctl_d[d-1];
            assign ctl_d[d] = q;
        end
    endgenerate

    // ------------------------------------------------------------------
    // 3. skew networks: row i of A delayed by i, column j of B delayed by j
    //    (each stage is enabled by the valid bit at that stage)
    // ------------------------------------------------------------------
    wire [DW-1:0] a_sk [0:N-1];   // operand entering PE(i,0)
    wire [DW-1:0] b_sk [0:N-1];   // operand entering PE(0,j)

    genvar i, j, s;
    generate
        for (i = 0; i < N; i = i + 1) begin : g_skew
            wire [DW-1:0] a_ch [0:i];
            wire [DW-1:0] b_ch [0:i];
            assign a_ch[0] = a_r[i*DW +: DW];
            assign b_ch[0] = b_r[i*DW +: DW];
            for (s = 1; s <= i; s = s + 1) begin : g_st
                reg [DW-1:0] qa, qb;
                if (DP_RST) begin : g_r
                    always @(posedge clk or negedge rst_n)
                        if (!rst_n) begin
                            qa <= {DW{1'b0}};
                            qb <= {DW{1'b0}};
                        end else if (ctl_d[s-1][2]) begin
                            qa <= a_ch[s-1];
                            qb <= b_ch[s-1];
                        end
                end else begin : g_nr
                    always @(posedge clk)
                        if (ctl_d[s-1][2]) begin
                            qa <= a_ch[s-1];
                            qb <= b_ch[s-1];
                        end
                end
                assign a_ch[s] = qa;
                assign b_ch[s] = qb;
            end
            assign a_sk[i] = a_ch[i];
            assign b_sk[i] = b_ch[i];
        end
    endgenerate

    // ------------------------------------------------------------------
    // 4. PE grid
    //    a/ctl flow left->right along a row, b flows top->bottom
    // ------------------------------------------------------------------
    wire [DW-1:0]    a_w [0:N-1][0:N];
    wire [DW-1:0]    b_w [0:N][0:N-1];
    wire             v_w [0:N-1][0:N];
    wire             f_w [0:N-1][0:N];
    wire             l_w [0:N-1][0:N];
    wire [ACC_W-1:0] res_w [0:N-1][0:N-1];
    wire             dn_w  [0:N-1][0:N-1];

    generate
        for (i = 0; i < N; i = i + 1) begin : g_rowin
            assign a_w[i][0] = a_sk[i];
            assign v_w[i][0] = ctl_d[i][2];
            assign f_w[i][0] = ctl_d[i][1];
            assign l_w[i][0] = ctl_d[i][0];
            assign b_w[0][i] = b_sk[i];
        end

        for (i = 0; i < N; i = i + 1) begin : g_r
            for (j = 0; j < N; j = j + 1) begin : g_c
                pe #(.DW(DW), .ACC_W(ACC_W), .DP_RST(DP_RST), .MAC_PIPE(MAC_PIPE)) u_pe (
                    .clk   (clk),
                    .rst_n (rst_n),
                    .a_in  (a_w[i][j]),
                    .b_in  (b_w[i][j]),
                    .v_in  (v_w[i][j]),
                    .f_in  (f_w[i][j]),
                    .l_in  (l_w[i][j]),
                    .a_out (a_w[i][j+1]),
                    .b_out (b_w[i+1][j]),
                    .v_out (v_w[i][j+1]),
                    .f_out (f_w[i][j+1]),
                    .l_out (l_w[i][j+1]),
                    .res   (res_w[i][j]),
                    .done  (dn_w[i][j])
                );
            end
        end
    endgenerate

    // ------------------------------------------------------------------
    // 5. read-out: row i is complete when its last PE (column N-1) has
    //    captured the result -> its 'done' output is a 1-cycle pulse.
    //    Rows finish on consecutive cycles, so the pulses are one-hot
    //    as long as tiles are issued no faster than every max(K,N) cycles.
    // ------------------------------------------------------------------
    wire [N-1:0] row_done;
    generate
        for (i = 0; i < N; i = i + 1) begin : g_done
            assign row_done[i] = dn_w[i][N-1];
        end
    endgenerate

    // one-hot AND-OR mux and one-hot -> binary encoder
    reg [N*ACC_W-1:0] mux_data;
    reg [RW-1:0]      mux_row;
    integer r, c;
    always @(*) begin
        mux_data = {N*ACC_W{1'b0}};
        mux_row  = {RW{1'b0}};
        for (r = 0; r < N; r = r + 1) begin
            if (row_done[r])
                mux_row = mux_row | r[RW-1:0];
            for (c = 0; c < N; c = c + 1)
                mux_data[c*ACC_W +: ACC_W] = mux_data[c*ACC_W +: ACC_W]
                                           | (res_w[r][c] & {ACC_W{row_done[r]}});
        end
    end

    generate
        if (OUT_PIPE) begin : g_opipe
            reg               ov_q;
            reg [RW-1:0]      or_q;
            reg [N*ACC_W-1:0] od_q;
            always @(posedge clk or negedge rst_n)
                if (!rst_n) ov_q <= 1'b0;
                else        ov_q <= |row_done;
            if (DP_RST) begin : g_r
                always @(posedge clk or negedge rst_n)
                    if (!rst_n) begin
                        or_q <= {RW{1'b0}};
                        od_q <= {N*ACC_W{1'b0}};
                    end else if (|row_done) begin
                        or_q <= mux_row;
                        od_q <= mux_data;
                    end
            end else begin : g_nr
                always @(posedge clk)
                    if (|row_done) begin
                        or_q <= mux_row;
                        od_q <= mux_data;
                    end
            end
            assign out_valid = ov_q;
            assign out_row   = or_q;
            assign out_data  = od_q;
        end else begin : g_ocomb
            assign out_valid = |row_done;
            assign out_row   = mux_row;
            assign out_data  = mux_data;
        end
    endgenerate

endmodule
