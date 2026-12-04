`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// adc_capture : IOB input register + capture register for a 10-bit parallel ADC.
//               NOT USED in the current design; kept for future ADC-based work.
//               Note: the board's ADC input range is +-1 V.
//////////////////////////////////////////////////////////////////////////////////
module adc_capture #(
    parameter TWOS_COMP = 0
)(
    input            clk,
    input      [9:0] adc_pins,     // straight from the ADC data pins
    input            capture_en,   // from adc_clk_gen
    output reg [9:0] adc_sample = 0
);
    (* IOB = "TRUE" *) reg [9:0] adc_iob = 0;   // placed inside the I/O pads

    always @(posedge clk) begin
        adc_iob <= adc_pins;                     // no logic between pin and this register
        if (capture_en)
            adc_sample <= TWOS_COMP ? {~adc_iob[9], adc_iob[8:0]} : adc_iob;
    end
endmodule
