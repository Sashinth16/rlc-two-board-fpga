`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// samp_gen : 10 kHz sample clock for Filter.v (100 MHz / 10 000). The filter
//            coefficients assume T = 100 us, so this rate must not change.
//////////////////////////////////////////////////////////////////////////////////
module samp_gen(input clk, output reg f_samp = 0
    );
    reg [13:0]cnt = 0;
    always@(posedge clk) begin 
        if(cnt == 9999) cnt <= 0;
        else cnt <= cnt +1;
        if(cnt<5000) f_samp <= 1;
        else f_samp <= 0;
    end
endmodule
