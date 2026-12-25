// counter.v -- Parameterized up-counter with enable and synchronous reset
// Part of "Verilog by Building" (Chapter 2)
`timescale 1ns/1ps

module counter #(
    parameter WIDTH = 4
) (
    input  wire             clk,
    input  wire             rst,     // synchronous, active high
    input  wire             enable,
    output reg  [WIDTH-1:0] count,
    output wire             tick     // pulses high for one cycle on wrap
);
    assign tick = enable & (count == {WIDTH{1'b1}});

    always @(posedge clk) begin
        if (rst)
            count <= {WIDTH{1'b0}};
        else if (enable)
            count <= count + 1'b1;
    end
endmodule
