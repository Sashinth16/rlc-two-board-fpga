`timescale 1ns / 1ps
// Board B step response: Q1 held at 1 (V_in = 0.999) from t = 0, filter mode.
// Writes trace_step.csv : time_ms, board_b_dac_code   (every 50 us)
module trace_step;
  reg clk = 0; always #5 clk = ~clk;
  wire dB; wire [11:0] VoB;
  top_plant B (.clk(clk), .closed_loop_switch(1'b1), .Q1(1'b1), .dac_clk(dB), .Vo(VoB));
  integer f;
  initial begin
    f = $fopen("trace_step.csv"); $fdisplay(f, "time_ms,dac_code");
    fork
      forever begin #50000 $fdisplay(f, "%0.3f,%0d", $realtime/1e6, VoB); end
      begin #120_000_000 $fclose(f); $finish; end
    join
  end
endmodule
