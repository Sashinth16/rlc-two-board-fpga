`timescale 1ns / 1ps

module input_generator(f_in,V_in);
input f_in;
output signed [10:0] V_in;

parameter Vmax=11'sb0_1111111111; //0_1000000000;//
parameter Vmin=11'sb0_0000000000; //1_1000000000;//

assign V_in=f_in?Vmax:Vmin; //Q1.10
endmodule
