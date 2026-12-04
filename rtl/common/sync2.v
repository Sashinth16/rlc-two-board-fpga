`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// sync2 : 2-flip-flop synchroniser for asynchronous inputs (switches, the q wire
//         from the other board). W = number of bits. ASYNC_REG keeps the two
//         flops adjacent so the first one has a full clock period to settle.
//////////////////////////////////////////////////////////////////////////////////

module sync2 #(
    parameter W = 3
)(
    input              clk,
    input      [W-1:0] d,
    output     [W-1:0] q
);
    (* ASYNC_REG = "TRUE" *) reg [W-1:0] ff1 = 0;
    (* ASYNC_REG = "TRUE" *) reg [W-1:0] ff2 = 0;

    always @(posedge clk) begin
        ff1 <= d;
        ff2 <= ff1;
    end

    assign q = ff2;
endmodule
