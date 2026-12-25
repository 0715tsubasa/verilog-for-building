// debouncer.v -- Two-flop synchronizer + stability counter
// Part of "Verilog by Building" (Chapter 3)
//
// STABLE_CYCLES: how many clock cycles the input must stay constant
// before the output follows it. For a 50 MHz clock and a 10 ms
// debounce window: 50_000_000 * 0.010 = 500_000 cycles.
`timescale 1ns/1ps

module debouncer #(
    parameter STABLE_CYCLES = 500_000
) (
    input  wire clk,
    input  wire rst,        // synchronous, active high
    input  wire btn_in,     // raw, bouncy, asynchronous input
    output reg  btn_out,    // clean, synchronized output
    output wire btn_rise,   // one-cycle pulse on 0 -> 1
    output wire btn_fall    // one-cycle pulse on 1 -> 0
);
    // --- Stage 1: two-flop synchronizer (metastability guard) ---
    reg sync_0, sync_1;
    always @(posedge clk) begin
        if (rst) begin
            sync_0 <= 1'b0;
            sync_1 <= 1'b0;
        end else begin
            sync_0 <= btn_in;
            sync_1 <= sync_0;
        end
    end

    // --- Stage 2: stability counter ---
    // Width that can hold STABLE_CYCLES-1
    localparam CNT_W = (STABLE_CYCLES > 1) ? $clog2(STABLE_CYCLES) : 1;
    reg [CNT_W-1:0] cnt;
    reg             btn_prev;

    always @(posedge clk) begin
        if (rst) begin
            cnt      <= {CNT_W{1'b0}};
            btn_out  <= 1'b0;
            btn_prev <= 1'b0;
        end else begin
            btn_prev <= btn_out;
            if (sync_1 == btn_out) begin
                // Input agrees with output: nothing pending.
                cnt <= {CNT_W{1'b0}};
            end else if (cnt == STABLE_CYCLES - 1) begin
                // Input has disagreed long enough: accept it.
                btn_out <= sync_1;
                cnt     <= {CNT_W{1'b0}};
            end else begin
                cnt <= cnt + 1'b1;
            end
        end
    end

    assign btn_rise =  btn_out & ~btn_prev;
    assign btn_fall = ~btn_out &  btn_prev;
endmodule
