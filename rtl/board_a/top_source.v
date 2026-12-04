`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Board A top level : source / switch
//   Port names follow the lab constraint file exactly (only comment in/out there).
//   closed_loop_switch    (SW1) : 0 = PWM levels on DAC1, 1 = calibration ramp on DAC1
//   ref_transient_switch  (SW3) + load_transient_switch (SW2) : duty select
//                                 00 = 30 %, 01 = 50 %, 10 = 70 %, 11 = 90 %
//   Q1 (G13 header pin)         : PWM gate signal q -> wired to Board B's G13
//////////////////////////////////////////////////////////////////////////////////
module top_source (
    input  wire        clk,                    // G4, 100 MHz
    input  wire        closed_loop_switch,     // SW1 (M1) : mode
    input  wire        load_transient_switch,  // SW2 (L2) : duty select bit 0
    input  wire        ref_transient_switch,   // SW3 (L1) : duty select bit 1
    output wire        dac_clk,                // N10
    output wire [11:0] Vo,                     // DAC1 data: [11] = H13 ... [0] = P11
    output wire        Q1                      // J12 = header G13 : gate signal q
);

    // ---------------- internal wires ----------------
    wire [2:0]  sw_sync;    // [0] = mode, [2:1] = duty select (synchronised)
    wire        gate;       // PWM gate from pwm_gen
    wire [11:0] ramp;       // sawtooth from ramp_gen
    wire [16:0] pwm_cnt;    // pwm_gen period counter (unused for now)

    // ---------------- switch synchroniser ----------------
    sync2 #(.W(3)) u_sync (
        .clk (clk),
        .d   ({ref_transient_switch, load_transient_switch, closed_loop_switch}),
        .q   (sw_sync)
    );

    // ---------------- 1 kHz PWM ----------------
    pwm_gen u_pwm (
        .clk     (clk),
        .dut_sel (sw_sync[2:1]),
        .gate    (gate),
        .cnt     (pwm_cnt)
    );

    // ---------------- calibration sawtooth ----------------
    ramp_gen u_ramp (
        .clk  (clk),
        .ramp (ramp)
    );

    // ---------------- DAC1 data + registered gate output q ----------------
    dac_out #(
        .LOW_CODE  (12'd0),
        .HIGH_CODE (12'd4095)
    ) u_dac (
        .clk      (clk),
        .mode     (sw_sync[0]),
        .gate     (gate),
        .ramp     (ramp),
        .dac_data (Vo),
        .trig     (Q1)          // registered copy of the gate = signal q
    );

    // ---------------- DAC clock ----------------
    dac_clk_gen u_dclk (
        .clk     (clk),
        .dac_clk (dac_clk)
    );

endmodule
