`timescale 1ns / 1ps

module Filter(f_samp,V_in,Vo);
input f_samp;
input signed [10:0] V_in; //Q1.10
output reg signed [15:0] Vo=0; //Q5.11

parameter x0=13'sb0_000000001010; //0.0025, Q1.12
parameter x1=13'sb0_000000010100; //0.005, Q1.12
parameter x2=13'sb0_000000001010; //0.0025, Q1.12
parameter y1=14'sb10_000001010001; //-1.9802, Q2.12
parameter y2=13'sb0_111111010111; //0.9901, Q1.12
parameter Vmax=29'sb0001111_1111111111111111111111; //max value of Q5.22 format in Q7.22 format
parameter Vmin=29'sb1110000_0000000000000000000000; //min value of Q5.22 format in Q7.22 format

reg signed [23:0] m1,m2,m3;
reg signed [10:0] V_in_prev1=0,V_in_prev2=0;
reg signed [29:0] m4;
reg signed [28:0] Vo_temp;
reg signed [28:0] m5;
reg signed [15:0] Vo_prev1=0,Vo_prev2=0;

always@(posedge f_samp) begin
m1=x0*V_in; //Q2.22
m2=x1*V_in_prev1; //Q2.22
m3=x2*V_in_prev2; //Q2.22

m4=y1*Vo_prev1; //Q7.23
m5=y2*Vo_prev2; //Q6.23

Vo_temp={m1[22],m1[22],m1[22],m1[22],m1[22],m1[22],m1[22:0]}+{m2[22],m2[22],m2[22],m2[22],m2[22],m2[22],m2[22:0]}+{m3[22],m3[22],m3[22],m3[22],m3[22],m3[22],m3[22:0]}-{m4[28],m4[28:1]}-{m5[27],m5[27],m5[27:1]}; //Q7.22

if(Vo_temp>Vmax)Vo_temp=Vmax;
else if(Vo_temp<Vmin) Vo_temp=Vmin;

Vo={Vo_temp[28],Vo_temp[25:11]}; //Q5.11

V_in_prev2=V_in_prev1; //Q1.10
V_in_prev1=V_in; //Q1.10
Vo_prev2=Vo_prev1; //Q5.11
Vo_prev1=Vo; //Q5.11
end
endmodule
