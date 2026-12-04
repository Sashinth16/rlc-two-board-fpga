`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// adc_clk_gen : 10 MHz ADC clock + 1-clock capture strobe (70 ns after the ADC
//               clock edge). NOT USED in the current design (the gate signal
//               travels over a GPIO wire); kept for future ADC-based work.
//////////////////////////////////////////////////////////////////////////////////
module adc_clk_gen(
    input      clk,
    output reg f_adc      = 0,
    output reg capture_en = 0
);
    reg [3:0] cnt = 0;

    always @(posedge clk) begin
        if (cnt == 9) cnt <= 0;          // 0..9 = 10 states → 10 MHz
        else          cnt <= cnt + 1;

        f_adc      <= (cnt < 5);         // high for counts 0-4, low for 5-9 → 50 % duty
        capture_en <= (cnt == 7);        // 1-clock pulse, once every 10 clocks
    end
endmodule
