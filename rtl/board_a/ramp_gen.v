`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// ramp_gen : calibration sawtooth for DAC1. Free-running 20-bit counter, output
//            = top 12 bits -> 0..4095, +1 every 256 clocks, period 2^20 clocks
//            (10.49 ms, ~95 Hz).
//////////////////////////////////////////////////////////////////////////////////
module ramp_gen(input clk, output reg [11:0] ramp = 0);

    reg [19:0] cnt = 0;

    always @(posedge clk) begin
        cnt  <= cnt + 1;
        ramp <= cnt[19:8];      // 0..4095, +1 every 256 clocks, period 2^20 clocks (10.49 ms)
    end
endmodule
