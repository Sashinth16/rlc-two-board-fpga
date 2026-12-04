`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// dac_format : scales pass-through input or filter output to a 12-bit DAC code
//   Same scale for both paths:  DAC code = 2048 + 1024 * v   (v = -2 ... +2)
//   mode = 0 : pass-through (filter input V_in, Q1.10)
//   mode = 1 : filter output (Vo, Q5.11)
//////////////////////////////////////////////////////////////////////////////////
module dac_format (
    input             clk,
    input             mode,          // 0 = pass-through, 1 = filter
    input      [10:0] v_in,          // Q1.10  (filter input)
    input      [15:0] vo_filt,       // Q5.11  (filter output)
    output reg [11:0] dac_code = 12'd2048
);
    // Q1.10 -> sign-extend by 1 (= divide by 2, range +-2) -> invert MSB (offset binary)
    wire [11:0] pass = { ~v_in[10],    v_in[10], v_in[9:0] };

    // Q5.11 -> keep sign + bits 11:1 (range +-2, 10 fraction bits) -> invert MSB
    wire [11:0] filt = { ~vo_filt[15], vo_filt[11:1] };

    always @(posedge clk)
        dac_code <= mode ? filt : pass;
endmodule
