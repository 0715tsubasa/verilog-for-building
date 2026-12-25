// tick_gen.v -- Clock divider that emits a one-cycle pulse
// Example: 50 MHz in, 1 Hz tick out -> DIVISOR = 50_000_000
`timescale 1ns/1ps

module tick_gen #(
    parameter DIVISOR = 50_000_000
) (
    input  wire clk,
    input  wire rst,
    output wire tick
);
    localparam CNT_W = (DIVISOR > 1) ? $clog2(DIVISOR) : 1;
    reg [CNT_W-1:0] cnt;

    assign tick = (cnt == DIVISOR - 1);

    always @(posedge clk) begin
        if (rst || tick)
            cnt <= {CNT_W{1'b0}};
        else
            cnt <= cnt + 1'b1;
    end
endmodule
