`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// dac_clk_gen : 25 MHz, 50 % duty DAC clock from the 100 MHz system clock
//               (free-running 2-bit counter, registered output). Same frequency
//               as the lab's original RLC_1DAC design.
//////////////////////////////////////////////////////////////////////////////////
module dac_clk_gen(input clk, output reg dac_clk = 0);

    reg [1:0] counter1 = 0;

    always @(posedge clk) begin
        if (counter1 < 2) dac_clk <= 1;
        else              dac_clk <= 0;
        counter1 <= counter1 + 1;
    end
endmodule
