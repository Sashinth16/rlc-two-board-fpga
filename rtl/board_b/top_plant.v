`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Board B top level : plant (RLC model)
//   Gate signal q from Board A arrives on Q1 (header G13) -> synchronised ->
//   input_generator (professor's, unchanged) makes V_in = q ? 0.999 : 0 ->
//   Filter.v (professor's, unchanged, 10 kHz) -> DAC1
//   closed_loop_switch (SW1) : 0 = pass-through (DAC shows V_in), 1 = RLC output
//   DAC scale for both modes: code = 2048 + 1024*v  (v = -2 ... +2)
//   Port names follow the lab constraint file exactly (only comment in/out there).
//////////////////////////////////////////////////////////////////////////////////
module top_plant (
    input  wire        clk,                 // G4, 100 MHz
    input  wire        closed_loop_switch,  // SW1 (M1) : mode
    input  wire        Q1,                  // J12 = header G13 : gate signal q from Board A
    output wire        dac_clk,             // N10
    output wire [11:0] Vo                   // DAC1 data: [11] = H13 ... [0] = P11
);

    // ---------------- internal wires ----------------
    wire [1:0]  in_sync;       // [0] = mode, [1] = q   (both synchronised)
    wire        mode = in_sync[0];
    wire        q    = in_sync[1];
    wire        f_samp;        // 10 kHz filter clock
    wire [10:0] V_in;          // filter input,  Q1.10
    wire [15:0] Vo_filt;       // filter output, Q5.11

    // ---------------- synchroniser: switch + q from the other board ----------------
    sync2 #(.W(2)) u_sync (
        .clk (clk),
        .d   ({Q1, closed_loop_switch}),
        .q   (in_sync)
    );

    // ---------------- q -> switch-node voltage (professor's module) ----------------
    input_generator IN (
        .f_in (q),
        .V_in (V_in)
    );

    // ---------------- 10 kHz sample clock ----------------
    samp_gen u_samp (
        .clk    (clk),
        .f_samp (f_samp)
    );

    // ---------------- RLC filter (professor's, unchanged) ----------------
    Filter FILTER (
        .f_samp (f_samp),
        .V_in   (V_in),
        .Vo     (Vo_filt)
    );

    // ---------------- DAC scaling + mode select ----------------
    dac_format u_fmt (
        .clk      (clk),
        .mode     (mode),
        .v_in     (V_in),
        .vo_filt  (Vo_filt),
        .dac_code (Vo)
    );

    // ---------------- DAC clock ----------------
    dac_clk_gen u_dclk (
        .clk     (clk),
        .dac_clk (dac_clk)
    );

endmodule
