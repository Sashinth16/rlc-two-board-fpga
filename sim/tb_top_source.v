`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// tb_top_source : self-checking testbench for Board A (top_source)
//   Checks: dac_clk = 25 MHz, PWM period = 1 ms, duty 30/50/70/90 % from switches,
//           DAC levels 0/4095 matching Q1, ramp mode sweeps 0..4095 in +1 steps.
//   Simulated time ~ 17 ms. In Vivado: Run Behavioral Simulation, then type
//   "run all" in the Tcl console. Results are printed in the Tcl console.
//////////////////////////////////////////////////////////////////////////////////
module tb_top_source;

    // ---------------- DUT connections ----------------
    reg         clk     = 0;
    reg         sw_mode = 0;          // SW1: 0 = PWM, 1 = ramp
    reg  [1:0]  sw_duty = 2'b00;      // SW3, SW2
    wire        dac_clk;
    wire [11:0] dac_data;
    wire        q1;                    // gate signal q (Q1 pin)

    top_source dut (
        .clk                   (clk),
        .closed_loop_switch    (sw_mode),
        .load_transient_switch (sw_duty[0]),
        .ref_transient_switch  (sw_duty[1]),
        .dac_clk               (dac_clk),
        .Vo                    (dac_data),
        .Q1                    (q1)
    );

    always #5 clk = ~clk;             // 100 MHz

    // ---------------- measurement (sampled on falling clk edge) ----------------
    integer cyc = 0;                  // clock-cycle counter
    reg     q1_d = 0, dclk_d = 0;
    integer t_rise = -1, t_fall = -1;
    integer last_period = 0, last_high = 0;
    integer dclk_rise = -1, dclk_period = 0, dclk_bad = 0;
    integer lvl_bad = 0, match_bad = 0;
    integer errors = 0;

    always @(negedge clk) begin
        cyc = cyc + 1;
        // q1 edges -> period and high time in clock cycles
        if (q1 && !q1_d) begin
            if (t_rise >= 0) begin
                last_period = cyc - t_rise;
                last_high   = t_fall - t_rise;
            end
            t_rise = cyc;
        end
        if (!q1 && q1_d) t_fall = cyc;
        q1_d = q1;
        // dac_clk period must be 4 cycles
        if (dac_clk && !dclk_d) begin
            if (dclk_rise >= 0) begin
                dclk_period = cyc - dclk_rise;
                if (dclk_period != 4) dclk_bad = dclk_bad + 1;
            end
            dclk_rise = cyc;
        end
        dclk_d = dac_clk;
        // PWM mode: DAC must be exactly 0 or 4095 and follow q1
        if (!sw_mode && cyc > 10) begin
            if (dac_data != 12'd0 && dac_data != 12'd4095) lvl_bad = lvl_bad + 1;
            if ((dac_data == 12'd4095) != q1)            match_bad = match_bad + 1;
        end
    end

    // ---------------- ramp checker ----------------
    reg     ramp_on = 0;
    integer rmin = 4095, rmax = 0, rstep_bad = 0, rwraps = 0;
    reg [11:0] rprev = 0;
    always @(negedge clk) if (ramp_on) begin
        if (dac_data < rmin) rmin = dac_data;
        if (dac_data > rmax) rmax = dac_data;
        if (dac_data != rprev) begin
            if (rprev == 12'd4095 && dac_data == 12'd0) rwraps = rwraps + 1;
            else if (dac_data != rprev + 12'd1)          rstep_bad = rstep_bad + 1;
        end
        rprev = dac_data;
    end

    // ---------------- helper: wait 3 PWM periods, then check the last one ----------------
    task check_duty;
        input [1:0]   sel;
        input integer expected_high;
        begin
            sw_duty = sel;
            repeat (3) @(posedge q1);
            if (last_period == 100000 && last_high == expected_high)
                $display("PASS  duty %b : period = %0d clk (1 ms), high = %0d clk (%0d %%)",
                         sel, last_period, last_high, last_high/1000);
            else begin
                $display("FAIL  duty %b : period = %0d clk (expect 100000), high = %0d clk (expect %0d)",
                         sel, last_period, last_high, expected_high);
                errors = errors + 1;
            end
        end
    endtask

    // ---------------- test sequence ----------------
    initial begin
        $display("==== Board A (top_source) test start ====");
        #1;
        check_duty(2'b00, 30000);
        check_duty(2'b01, 50000);
        check_duty(2'b10, 70000);
        check_duty(2'b11, 90000);

        if (dclk_bad == 0 && dclk_period == 4)
            $display("PASS  dac_clk : period = 4 clk = 40 ns (25 MHz)");
        else begin
            $display("FAIL  dac_clk : period = %0d clk, bad periods = %0d", dclk_period, dclk_bad);
            errors = errors + 1;
        end

        if (lvl_bad == 0 && match_bad == 0)
            $display("PASS  PWM mode : DAC only 0 / 4095 and always matching Q1");
        else begin
            $display("FAIL  PWM mode : %0d wrong levels, %0d q1 mismatches", lvl_bad, match_bad);
            errors = errors + 1;
        end

        // ---- ramp mode ----
        sw_mode = 1;
        repeat (10) @(negedge clk);          // let the switch pass the synchroniser
        rprev   = dac_data;
        ramp_on = 1;
        repeat (1100000) @(negedge clk);     // > one full ramp period (1 048 576 clk)
        ramp_on = 0;
        if (rmin == 0 && rmax == 4095 && rstep_bad == 0 && rwraps >= 1)
            $display("PASS  ramp mode : full sweep 0..4095, +1 steps, %0d wrap(s)", rwraps);
        else begin
            $display("FAIL  ramp mode : min %0d max %0d, bad steps %0d, wraps %0d", rmin, rmax, rstep_bad, rwraps);
            errors = errors + 1;
        end

        if (errors == 0) $display("==== Board A : ALL TESTS PASSED ====");
        else             $display("==== Board A : %0d TEST(S) FAILED ====", errors);
        $finish;
    end
endmodule
