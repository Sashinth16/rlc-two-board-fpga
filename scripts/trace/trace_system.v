`timescale 1ns / 1ps
// Two-board trace: real Board A (top_source) drives real Board B (top_plant) over
// the Q1 wire. Board B in RLC-filter mode. Duty: 50 % -> 70 % -> 30 %.
// Writes trace_system.csv : time_ms, q, board_b_dac_code   (every 20 us)
module trace_system;
  reg clkA = 0, clkB = 0;
  always #5     clkA = ~clkA;
  always #5.003 clkB = ~clkB;               // two independent oscillators
  reg  [1:0] duty = 2'b01;                  // {SW3,SW2}: 01 = 50 %
  wire dA, dB, q; wire [11:0] VoA, VoB;
  top_source A (.clk(clkA), .closed_loop_switch(1'b0), .load_transient_switch(duty[0]),
                .ref_transient_switch(duty[1]), .dac_clk(dA), .Vo(VoA), .Q1(q));
  top_plant  B (.clk(clkB), .closed_loop_switch(1'b1), .Q1(q), .dac_clk(dB), .Vo(VoB));
  integer f;
  initial begin
    f = $fopen("trace_system.csv"); $fdisplay(f, "time_ms,q,dac_code");
    fork
      forever begin #20000 $fdisplay(f, "%0.3f,%0d,%0d", $realtime/1e6, q, VoB); end
      begin #80_000_000 duty = 2'b10; #80_000_000 duty = 2'b00; #80_000_000 $fclose(f); $finish; end
    join
  end
endmodule
