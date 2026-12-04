`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// tb_top_plant : self-checking testbench for Board B (top_plant)
//   Q1 is driven by a 1 kHz gate signal q (what Board A sends over the G13 wire),
//   generated from a slightly different clock, like a real second board.
//   Checks: dac_clk = 25 MHz, pass-through shows 2048 / 3071,
//           filter settles to ~duty x input at 50 % and 70 % duty.
//   Simulated time ~ 102 ms (can take a few minutes in Vivado).
//   In Vivado: Run Behavioral Simulation, then type "run all" in the Tcl console.
//   Uses only top_plant's ports (no internal signal names), so it works with
//   any correct top_plant.
//////////////////////////////////////////////////////////////////////////////////
module tb_top_plant;

    // ---------------- DUT connections ----------------
    reg         clk     = 0;
    reg         sw_mode = 0;           // SW1: 0 = pass-through, 1 = filter
    reg         q1      = 0;           // gate signal q from "Board A"
    wire        dac_clk;
    wire [11:0] dac_data;

    top_plant dut (
        .clk                (clk),
        .closed_loop_switch (sw_mode),
        .Q1                 (q1),
        .dac_clk            (dac_clk),
        .Vo                 (dac_data)
    );

    always #5 clk = ~clk;              // Board B: 100 MHz

    // ---------------- "Board A": 1 kHz gate q from its own clock ----------------
    reg     clkA = 0;
    always #5.003 clkA = ~clkA;        // slightly different oscillator
    integer duty_pct = 50;
    integer a_cnt    = 0;              // 0 .. 99 999
    always @(posedge clkA) begin
        a_cnt = (a_cnt == 99999) ? 0 : a_cnt + 1;
        q1   <= (a_cnt < duty_pct * 1000);
    end

    // ---------------- measurement (sampled on falling clk edge) ----------------
    integer cyc = 0;
    reg     dc_d = 0;
    integer dc_rise = -1, dc_per = 0;
    always @(negedge clk) begin
        cyc = cyc + 1;
        if (dac_clk && !dc_d) begin if (dc_rise >= 0) dc_per = cyc - dc_rise; dc_rise = cyc; end
        dc_d = dac_clk;
    end

    reg     meas_on = 0;
    integer dmin = 4095, dmax = 0, other = 0, n = 0;
    real    sum = 0.0, avg_v = 0.0;
    always @(negedge clk) if (meas_on) begin
        if (dac_data < dmin) dmin = dac_data;
        if (dac_data > dmax) dmax = dac_data;
        if (dac_data != 12'd2048 && dac_data != 12'd3071) other = other + 1;
        sum = sum + dac_data;
        n   = n + 1;
    end

    task start_meas; begin dmin = 4095; dmax = 0; other = 0; n = 0; sum = 0.0; meas_on = 1; end endtask
    task stop_meas;  begin meas_on = 0; avg_v = (sum / n - 2048.0) / 1024.0; end endtask

    integer errors = 0;

    // ---------------- test sequence ----------------
    initial begin
        $display("==== Board B (top_plant) test start ====");

        repeat (30000) @(negedge clk);                 // 300 us
        if (dc_per == 4)     $display("PASS  dac_clk : period 4 clk = 40 ns (25 MHz)");
        else begin $display("FAIL  dac_clk period = %0d clk", dc_per); errors = errors + 1; end

        // ---- pass-through, 2 ms ----
        start_meas; repeat (200000) @(negedge clk); stop_meas;
        if (dmin == 2048 && dmax == 3071 && other == 0)
            $display("PASS  pass-through : DAC only 2048 (q=0) and 3071 (q=1)");
        else begin
            $display("FAIL  pass-through : min %0d max %0d, %0d unexpected codes", dmin, dmax, other);
            errors = errors + 1;
        end

        // ---- filter mode, 50 % duty ----
        sw_mode = 1;
        $display("      ... filter mode, 50 %% duty: settling 40 ms");
        repeat (4000000) @(negedge clk);
        start_meas; repeat (1000000) @(negedge clk); stop_meas;
        if (avg_v > 0.43 && avg_v < 0.52 && dmax > dmin)
            $display("PASS  filter 50 %% : output avg v = %0.3f (expect ~0.47), ripple %0d..%0d", avg_v, dmin, dmax);
        else begin
            $display("FAIL  filter 50 %% : output avg v = %0.3f (expect ~0.47), range %0d..%0d", avg_v, dmin, dmax);
            errors = errors + 1;
        end

        // ---- filter mode, 70 % duty ----
        duty_pct = 70;
        $display("      ... filter mode, 70 %% duty: settling 40 ms");
        repeat (4000000) @(negedge clk);
        start_meas; repeat (1000000) @(negedge clk); stop_meas;
        if (avg_v > 0.63 && avg_v < 0.72 && dmax > dmin)
            $display("PASS  filter 70 %% : output avg v = %0.3f (expect ~0.67), ripple %0d..%0d", avg_v, dmin, dmax);
        else begin
            $display("FAIL  filter 70 %% : output avg v = %0.3f (expect ~0.67), range %0d..%0d", avg_v, dmin, dmax);
            errors = errors + 1;
        end

        if (errors == 0) $display("==== Board B : ALL TESTS PASSED ====");
        else             $display("==== Board B : %0d TEST(S) FAILED ====", errors);
        $finish;
    end
endmodule
