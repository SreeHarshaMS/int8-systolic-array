// =============================================================================
// tb_sa_top.v  --  self-checking testbench for sa_top
//
//   xrun -sv rtl/*.v tb/tb_sa_top.v -defparam tb_sa_top.N=8 -access +rwc
//
//   Plusargs
//     +SEED=<n>     random seed                        (default 1)
//     +POWER        run only the power workload and dump sa_power.vcd
//     +WAVE         dump a full-signal VCD of the functional run (small N!)
//
//   Checks
//     * every element of every result tile against a golden model
//     * latency  = cycle(last output row) - cycle(first input beat)
//                = K + 2N - 1 (+1 if OUT_PIPE, +1 if MAC_PIPE)
//     * period   = distance between consecutive tiles' first output rows
//                = max(K, N)
//   Tests (per N)
//     K in {1, 2, N-1, N, N+1, 2N, 3N+5, 64}, 4 back-to-back tiles each,
//     saturated-operand tiles (-128 / 127), and a tile stream with random
//     bubbles (in_valid gaps) where only data is checked.
// =============================================================================
`timescale 1ns/1ps
module tb_sa_top;

    parameter N        = 4;
    parameter DW       = 8;
    parameter ACC_W    = 32;
    parameter DP_RST   = 1;
    parameter OUT_PIPE = 0;
    parameter MAC_PIPE = 0;
    parameter KMAX     = 256;
    parameter TQ       = 16;         // tile FIFO depth in the scoreboard
    parameter real TCLK = 10.0;      // ns (functional sim only)

    localparam RW = (N > 1) ? $clog2(N) : 1;

    // ------------------------------------------------------------------
    reg                  clk = 1'b0;
    reg                  rst_n = 1'b0;
    reg                  in_valid = 1'b0, in_first = 1'b0, in_last = 1'b0;
    reg  [N*DW-1:0]      a_in = 0, b_in = 0;
    wire                 out_valid;
    wire [RW-1:0]        out_row;
    wire [N*ACC_W-1:0]   out_data;

    always #(TCLK/2) clk = ~clk;

    sa_top #(.N(N), .DW(DW), .ACC_W(ACC_W), .DP_RST(DP_RST), .OUT_PIPE(OUT_PIPE), .MAC_PIPE(MAC_PIPE)) dut (
        .clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_first(in_first), .in_last(in_last),
        .a_in(a_in), .b_in(b_in),
        .out_valid(out_valid), .out_row(out_row), .out_data(out_data)
    );

    // ------------------------------------------------------------------
    // cycle index: cycle t starts at posedge t (posedges at TCLK/2 + t*TCLK)
    function integer cyc_now;
        input dummy;
        cyc_now = $rtoi(($realtime - TCLK/2.0) / TCLK);
    endfunction

    // ------------------------------------------------------------------
    // scoreboard
    reg signed [DW-1:0]    A [0:N-1][0:KMAX-1];
    reg signed [DW-1:0]    B [0:KMAX-1][0:N-1];
    reg signed [ACC_W-1:0] EXP [0:TQ-1][0:N-1][0:N-1];
    integer t_in_cyc  [0:TQ-1];       // cycle of first input beat
    integer t_K       [0:TQ-1];
    integer t_chk_tim [0:TQ-1];       // 1 = check latency/period for this tile
    integer t_first_row_cyc [0:TQ-1];

    integer wr_tile = 0;              // tiles issued
    integer rd_tile = 0;              // tiles fully received
    integer rd_row  = 0;
    integer errors  = 0;
    integer data_err = 0, lat_err = 0, per_err = 0;
    integer n_tiles = 0, n_checked_lat = 0, n_checked_per = 0;
    integer lat_meas = -1, per_meas = -1;
    integer seed = 1;
    integer i, j, k;
    reg     do_power, do_wave;

    // operand generation modes
    localparam M_RAND = 0, M_MIN = 1, M_MAX = 2, M_ALT = 3;

    task gen_tile;
        input integer K;
        input integer mode;
        integer ii, jj, kk;
        reg signed [ACC_W-1:0] s;
        begin
            for (kk = 0; kk < K; kk = kk + 1) begin
                for (ii = 0; ii < N; ii = ii + 1) begin
                    case (mode)
                        M_MIN:   A[ii][kk] = -8'sd128;
                        M_MAX:   A[ii][kk] =  8'sd127;
                        M_ALT:   A[ii][kk] = (kk % 2) ? 8'sd127 : -8'sd128;
                        default: A[ii][kk] = $random(seed);
                    endcase
                end
                for (jj = 0; jj < N; jj = jj + 1) begin
                    case (mode)
                        M_MIN:   B[kk][jj] = -8'sd128;
                        M_MAX:   B[kk][jj] = -8'sd128;
                        M_ALT:   B[kk][jj] = (kk % 2) ? 8'sd127 : -8'sd128;
                        default: B[kk][jj] = $random(seed);
                    endcase
                end
            end
            for (ii = 0; ii < N; ii = ii + 1)
                for (jj = 0; jj < N; jj = jj + 1) begin
                    s = 0;
                    for (kk = 0; kk < K; kk = kk + 1)
                        s = s + A[ii][kk] * B[kk][jj];
                    EXP[wr_tile % TQ][ii][jj] = s;
                end
        end
    endtask

    // send one tile; 'gap' = number of idle cycles after the tile,
    // 'bubbles' = insert random in_valid gaps inside the tile
    task send_tile;
        input integer K;
        input integer gap;
        input integer bubbles;
        input integer chk_tim;
        integer kk, ii, g;
        begin
            t_K[wr_tile % TQ]       = K;
            t_chk_tim[wr_tile % TQ] = chk_tim;
            kk = 0;
            while (kk < K) begin
                @(posedge clk); #1;
                if (bubbles && ($random(seed) % 3 == 0)) begin
                    in_valid = 0; in_first = 0; in_last = 0;
                end else begin
                    if (kk == 0) t_in_cyc[wr_tile % TQ] = cyc_now(0);
                    in_valid = 1;
                    in_first = (kk == 0);
                    in_last  = (kk == K-1);
                    for (ii = 0; ii < N; ii = ii + 1) begin
                        a_in[ii*DW +: DW] = A[ii][kk];
                        b_in[ii*DW +: DW] = B[kk][ii];
                    end
                    kk = kk + 1;
                end
            end
            wr_tile = wr_tile + 1;
            for (g = 0; g < gap; g = g + 1) begin
                @(posedge clk); #1;
                in_valid = 0; in_first = 0; in_last = 0;
                a_in = {N*DW{1'bx}};      // X on idle data: must never matter
                b_in = {N*DW{1'bx}};
            end
        end
    endtask

    task idle;
        input integer n;
        integer g;
        begin
            for (g = 0; g < n; g = g + 1) begin
                @(posedge clk); #1;
                in_valid = 0; in_first = 0; in_last = 0;
            end
        end
    endtask

    // run 'nt' back-to-back tiles of depth K at the maximum issue rate
    task burst;
        input integer K;
        input integer nt;
        input integer mode;
        integer t, P;
        begin
            P = (K > N) ? K : N;
            for (t = 0; t < nt; t = t + 1) begin
                gen_tile(K, mode);
                send_tile(K, P - K, 0, 1);
            end
        end
    endtask

    task drain;
        integer guard;
        begin
            idle(1);              // de-assert in_valid after the last beat
            guard = 0;
            while (rd_tile < wr_tile && guard < 4*KMAX + 8*N + 100) begin
                @(posedge clk);
                guard = guard + 1;
            end
            if (rd_tile < wr_tile) begin
                $display("ERROR: timeout, %0d tiles missing", wr_tile - rd_tile);
                errors = errors + 1;
            end
            idle(3);
        end
    endtask

    // ------------------------------------------------------------------
    // output monitor (samples mid-cycle)
    integer tq, lat, per, exp_lat, exp_per, cc;
    reg signed [ACC_W-1:0] got;
    always @(negedge clk) begin
        if (rst_n && out_valid && !do_power) begin
            tq = rd_tile % TQ;
            if (out_row !== rd_row[RW-1:0]) begin
                $display("ERROR: tile %0d expected row %0d got %0d", rd_tile, rd_row, out_row);
                errors = errors + 1; data_err = data_err + 1;
            end
            for (cc = 0; cc < N; cc = cc + 1) begin
                got = out_data[cc*ACC_W +: ACC_W];
                if (got !== EXP[tq][rd_row][cc]) begin
                    if (data_err < 20)
                        $display("ERROR: tile %0d C[%0d][%0d] = %0d, expected %0d",
                                 rd_tile, rd_row, cc, got, EXP[tq][rd_row][cc]);
                    errors = errors + 1; data_err = data_err + 1;
                end
            end
            if (rd_row == 0)
                t_first_row_cyc[tq] = cyc_now(0);
            if (rd_row == N-1) begin
                // latency check
                if (t_chk_tim[tq]) begin
                    lat     = cyc_now(0) - t_in_cyc[tq];
                    exp_lat = t_K[tq] + 2*N - 1 + OUT_PIPE + MAC_PIPE;
                    lat_meas = lat;
                    n_checked_lat = n_checked_lat + 1;
                    if (lat != exp_lat) begin
                        $display("ERROR: tile %0d (K=%0d) latency %0d, expected %0d",
                                 rd_tile, t_K[tq], lat, exp_lat);
                        errors = errors + 1; lat_err = lat_err + 1;
                    end
                    // period check vs previous tile of the same burst
                    if (rd_tile > 0 && t_chk_tim[(rd_tile-1) % TQ] &&
                        t_K[(rd_tile-1) % TQ] == t_K[tq] &&
                        t_in_cyc[tq] - t_in_cyc[(rd_tile-1) % TQ] ==
                            ((t_K[tq] > N) ? t_K[tq] : N)) begin
                        per     = t_first_row_cyc[tq] - t_first_row_cyc[(rd_tile-1) % TQ];
                        exp_per = (t_K[tq] > N) ? t_K[tq] : N;
                        per_meas = per;
                        n_checked_per = n_checked_per + 1;
                        if (per != exp_per) begin
                            $display("ERROR: tile %0d period %0d, expected max(K,N) = %0d",
                                     rd_tile, per, exp_per);
                            errors = errors + 1; per_err = per_err + 1;
                        end
                    end
                end
                rd_row  = 0;
                rd_tile = rd_tile + 1;
                n_tiles = n_tiles + 1;
            end else
                rd_row = rd_row + 1;
        end
    end

    // ------------------------------------------------------------------
    integer kl [0:7];
    integer ki, nb;
    initial begin
        if (!$value$plusargs("SEED=%d", seed)) seed = 1;
        do_power = $test$plusargs("POWER");
        do_wave  = $test$plusargs("WAVE");
        if (do_wave) begin
            $dumpfile("sa_wave.vcd");
            $dumpvars(0, tb_sa_top);
        end

        $display("=================================================================");
        $display(" tb_sa_top : N=%0d  DW=%0d  ACC_W=%0d  DP_RST=%0d  OUT_PIPE=%0d  MAC_PIPE=%0d  seed=%0d",
                 N, DW, ACC_W, DP_RST, OUT_PIPE, MAC_PIPE, seed);
        $display("=================================================================");

        repeat (3) @(posedge clk);
        #1 rst_n = 1'b1;
        idle(2);

        if (do_power) begin : power_run
            // 100 % utilisation workload: K = 64 (>= N), random int8,
            // 16 back-to-back tiles; VCD covers only this window.
            $dumpfile("sa_power.vcd");
            $dumpvars(0, tb_sa_top.dut);
            burst(64, 16, M_RAND);
            idle(2*N + 4);
            $dumpoff;
            $display("POWER workload done: %0d cycles at K=64, 16 tiles", 16*64 + 2*N + 4);
            $finish;
        end

        // ---- short demo for waveform screenshots: 3 tiles with K = N --
        if ($test$plusargs("DEMO")) begin : demo_run
            burst(N, 3, M_RAND);
            drain;
            $display("DEMO done: %0d tiles, data errors %0d, last latency %0d (K+2N-1+%0d = %0d)",
                     n_tiles, data_err, lat_meas, OUT_PIPE + MAC_PIPE,
                     N + 2*N - 1 + OUT_PIPE + MAC_PIPE);
            $finish;
        end

        // ---- timing + data tests over a range of K -------------------
        kl[0] = 1; kl[1] = 2; kl[2] = (N > 1) ? N-1 : 1; kl[3] = N;
        kl[4] = N+1; kl[5] = 2*N; kl[6] = 3*N+5; kl[7] = 64;
        for (ki = 0; ki < 8; ki = ki + 1) begin
            burst(kl[ki], 4, M_RAND);
            drain;
        end

        // ---- corner-value tiles --------------------------------------
        burst(N, 1, M_MIN);  drain;
        burst(N, 1, M_MAX);  drain;
        burst(2*N+3, 2, M_ALT); drain;
        burst(KMAX, 1, M_MIN); drain;   // largest magnitude sum

        // ---- bubbles inside tiles (data check only) ------------------
        for (nb = 0; nb < 4; nb = nb + 1) begin
            gen_tile(N + nb, M_RAND);
            send_tile(N + nb, N, 1, 0);
        end
        drain;

        // ---- summary --------------------------------------------------
        $display("-----------------------------------------------------------------");
        $display(" tiles checked        : %0d", n_tiles);
        $display(" data errors          : %0d", data_err);
        $display(" latency checks       : %0d (errors %0d)  last measured %0d",
                 n_checked_lat, lat_err, lat_meas);
        $display(" period  checks       : %0d (errors %0d)  last measured %0d",
                 n_checked_per, per_err, per_meas);
        $display(" formula              : latency = K+2N-1+%0d, period = max(K,N)",
                 OUT_PIPE + MAC_PIPE);
        if (errors == 0 && n_checked_lat > 0 && n_checked_per > 0)
            $display("RESULT N=%0d : PASS", N);
        else
            $display("RESULT N=%0d : FAIL (%0d errors)", N, errors);
        $display("-----------------------------------------------------------------");
        $finish;
    end

endmodule
