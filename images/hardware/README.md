# Hardware

| | |
|---|---|
| ![Bench](bench_setup.jpg) | **Bench setup**: three EPM Lab control cards, a mixed-domain oscilloscope and a triple-channel DC supply (±5 V for the cards). |
| ![Cards](control_cards.jpg) | **Control cards**: the 40-pin header (digital I/O G0–G21, analog inputs A0–A8, inductor-current inputs iL1–iL3, ±5 V, GND), DAC/ADC chips and the five slide switches. |
| ![Top](control_card_top.jpg) | **Control card, top**: Spartan-7 XC7S15 (FTGB196), 100 MHz oscillator, configuration flash (U1) with mode jumpers M0–M2, ADC1/ADC2, DAC1–DAC3, JTAG header, ±5 V connector, DONE LED, SW1–SW5. The silkscreen table next to ADC1 gives the MUX select mapping (S1 S0 = 00 → A0). |
| ![Bottom](control_card_bottom.jpg) | **Control card, bottom**: power regulators and the two analog multiplexers (MUX1, MUX2) in front of the ADCs. |
