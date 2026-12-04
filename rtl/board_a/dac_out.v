`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// dac_out : selects what DAC1 shows (mode 0 = PWM levels LOW_CODE/HIGH_CODE,
//           mode 1 = ramp) and outputs a registered copy of the gate (trig),
//           which top_source routes to the Q1 pin as the gate signal q.
//////////////////////////////////////////////////////////////////////////////////
module dac_out(input clk, input mode, input gate, input [11:0]ramp, output reg [11:0]dac_data = 0, output reg trig = 0 
    );
    parameter [11:0]LOW_CODE = 12'd0;
    parameter [11:0]HIGH_CODE = 12'd4095;
    always@(posedge clk)begin
        trig <= gate;
        if(mode)dac_data <= ramp;
        else if(gate) dac_data <= HIGH_CODE;
        else dac_data <= LOW_CODE; 
    end
endmodule
