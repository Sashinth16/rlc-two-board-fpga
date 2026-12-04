`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// pwm_gen : 1 kHz PWM gate with 4 duty presets (30/50/70/90 %).
//           17-bit period counter (0 .. 99 999), duty look-up table, and a shadow
//           register that loads a new duty only at the end of a period, so a
//           switch change never produces a shortened or stretched pulse.
//////////////////////////////////////////////////////////////////////////////////
module pwm_gen #(
    parameter PERIOD = 100000,          // 100 MHz / 1 kHz
    parameter CNT_W  = 17               // must hold PERIOD-1 = 99 999
)(
    input                  clk,
    input      [1:0]       dut_sel,
    output reg             gate = 0,
    output reg [CNT_W-1:0] cnt  = 0
);
    // duty lookup (combinational). A continuous assign is evaluated at time 0 in
    // simulation, so duty_cnt is never 'x' even if the switches never change.
    wire [CNT_W-1:0] duty_cnt = (dut_sel == 2'b00) ? (PERIOD/10)*3 :   // 30 %
                                (dut_sel == 2'b01) ? (PERIOD/10)*5 :   // 50 %
                                (dut_sel == 2'b10) ? (PERIOD/10)*7 :   // 70 %
                                                     (PERIOD/10)*9;    // 90 %
    reg  [CNT_W-1:0] duty_active = (PERIOD/10)*3;

    always @(posedge clk) begin
        if (cnt == PERIOD - 1) begin
            cnt         <= 0;
            duty_active <= duty_cnt;
        end else begin
            cnt <= cnt + 1;
        end
        gate <= (cnt < duty_active);
    end
endmodule
