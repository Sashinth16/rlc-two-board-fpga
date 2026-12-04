`timescale 1ns / 1ps
// Board A gate signal q for the four duty settings (3 ms each).
// Writes trace_pwm.csv : time_ms, q, duty_sel   (every 2 us)
module trace_pwm;
  reg clk = 0; always #5 clk = ~clk;
  reg [1:0] duty = 2'b00; wire d, q; wire [11:0] Vo;
  top_source A (.clk(clk), .closed_loop_switch(1'b0), .load_transient_switch(duty[0]),
                .ref_transient_switch(duty[1]), .dac_clk(d), .Vo(Vo), .Q1(q));
  integer f;
  initial begin
    f = $fopen("trace_pwm.csv"); $fdisplay(f, "time_ms,q,duty_sel");
    fork
      forever begin #2000 $fdisplay(f, "%0.3f,%0d,%0d", $realtime/1e6, q, duty); end
      begin #3_000_000 duty = 2'b01; #3_000_000 duty = 2'b10; #3_000_000 duty = 2'b11; #3_000_000 $fclose(f); $finish; end
    join
  end
endmodule
