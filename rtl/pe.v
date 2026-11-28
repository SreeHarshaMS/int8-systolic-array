// =============================================================================
// pe.v  --  INT8 output-stationary processing element
//
//   * Multiplies a signed 8-bit A operand (flowing left -> right) with a signed
//     8-bit B operand (flowing top -> bottom) and accumulates into a local
//     ACC_W-bit accumulator (output-stationary dataflow).
//   * Three control bits travel with the A operand along the row:
//       v : beat valid
//       f : first beat of a tile  -> accumulator is (re)loaded, not added
//       l : last  beat of a tile  -> finished sum is copied to the shadow
//                                    register 'res' so that the next tile can
//                                    start immediately (double buffering).
//   * All data registers are enabled only on valid beats, so an idle PE does
//     not toggle (and Genus can turn the enables into clock gates).
//   * 'done' pulses for one cycle when 'res' has just been updated.
//
//   Parameters
//     DW       operand width (8)
//     ACC_W    accumulator width (32)
//     DP_RST   1 = data-path registers have async reset (baseline)
//              0 = only control flags are reset (optimisation)
//     MAC_PIPE 0 = multiply and accumulate in one cycle (baseline)
//              1 = product register between multiplier and accumulator
//                  (+1 cycle latency, same throughput, shorter critical path)
// =============================================================================
`timescale 1ns/1ps
module pe #(
    parameter DW       = 8,
    parameter ACC_W    = 32,
    parameter DP_RST   = 1,
    parameter MAC_PIPE = 0
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire [DW-1:0]     a_in,
    input  wire [DW-1:0]     b_in,
    input  wire              v_in,
    input  wire              f_in,
    input  wire              l_in,
    output reg  [DW-1:0]     a_out,
    output reg  [DW-1:0]     b_out,
    output reg               v_out,
    output reg               f_out,
    output reg               l_out,
    output reg  [ACC_W-1:0]  res,
    output wire              done
);

    reg  [ACC_W-1:0] acc;

    // signed 8x8 product
    wire signed [2*DW-1:0] prod = $signed(a_in) * $signed(b_in);

    // ---- systolic forwarding: control flags (always reset) ------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            v_out <= 1'b0;
            f_out <= 1'b0;
            l_out <= 1'b0;
        end else begin
            v_out <= v_in;
            f_out <= f_in & v_in;
            l_out <= l_in & v_in;
        end
    end

    // ---- systolic forwarding: operands (enabled by v_in) --------------------
    generate
        if (DP_RST) begin : g_fw_rst
            always @(posedge clk or negedge rst_n)
                if (!rst_n) begin
                    a_out <= {DW{1'b0}};
                    b_out <= {DW{1'b0}};
                end else if (v_in) begin
                    a_out <= a_in;
                    b_out <= b_in;
                end
        end else begin : g_fw_nrst
            always @(posedge clk)
                if (v_in) begin
                    a_out <= a_in;
                    b_out <= b_in;
                end
        end
    endgenerate

    // ---- accumulate stage inputs (direct or through the product register) ----
    wire [2*DW-1:0] p_acc;     // product seen by the accumulator
    wire            v_acc, f_acc, l_acc;

    generate
        if (MAC_PIPE) begin : g_mp
            reg [2*DW-1:0] p_q;
            reg            v_q, f_q, l_q;
            always @(posedge clk or negedge rst_n)
                if (!rst_n) begin
                    v_q <= 1'b0;
                    f_q <= 1'b0;
                    l_q <= 1'b0;
                end else begin
                    v_q <= v_in;
                    f_q <= f_in & v_in;
                    l_q <= l_in & v_in;
                end
            if (DP_RST) begin : g_r
                always @(posedge clk or negedge rst_n)
                    if (!rst_n)    p_q <= {2*DW{1'b0}};
                    else if (v_in) p_q <= prod;
            end else begin : g_nr
                always @(posedge clk)
                    if (v_in) p_q <= prod;
            end
            assign p_acc = p_q;
            assign v_acc = v_q;
            assign f_acc = f_q;
            assign l_acc = l_q;
        end else begin : g_nmp
            assign p_acc = prod;
            assign v_acc = v_in;
            assign f_acc = f_in;
            assign l_acc = l_in;
        end
    endgenerate

    wire [ACC_W-1:0] p_ext   = {{(ACC_W-2*DW){p_acc[2*DW-1]}}, p_acc};
    wire [ACC_W-1:0] acc_nxt = (f_acc ? {ACC_W{1'b0}} : acc) + p_ext;

    // ---- accumulator + shadow (result) register -----------------------------
    generate
        if (DP_RST) begin : g_acc_rst
            always @(posedge clk or negedge rst_n)
                if (!rst_n) begin
                    acc <= {ACC_W{1'b0}};
                    res <= {ACC_W{1'b0}};
                end else begin
                    if (v_acc)         acc <= acc_nxt;
                    if (v_acc & l_acc) res <= acc_nxt;
                end
        end else begin : g_acc_nrst
            always @(posedge clk) begin
                if (v_acc)         acc <= acc_nxt;
                if (v_acc & l_acc) res <= acc_nxt;
            end
        end
    endgenerate

    // ---- done pulse (one cycle, aligned with the new 'res') -----------------
    generate
        if (MAC_PIPE) begin : g_done_mp
            reg done_q;
            always @(posedge clk or negedge rst_n)
                if (!rst_n) done_q <= 1'b0;
                else        done_q <= v_acc & l_acc;
            assign done = done_q;
        end else begin : g_done
            assign done = l_out;    // == registered (v_in & l_in)
        end
    endgenerate

endmodule
