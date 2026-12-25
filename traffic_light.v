// traffic_light.v -- Two-road traffic-light controller (Moore FSM)
// Part of "Verilog by Building" (Chapter 4)
//
// Sequence (one tick = one second in hardware; scaled down in sim):
//   NS green -> NS yellow -> all red -> EW green -> EW yellow -> all red -> ...
// The all-red clearance state is the part beginners forget and
// real intersections never skip.
`timescale 1ns/1ps

module traffic_light #(
    parameter GREEN_TICKS  = 30,
    parameter YELLOW_TICKS = 5,
    parameter RED_TICKS    = 2     // all-red clearance
) (
    input  wire       clk,
    input  wire       rst,         // synchronous, active high
    input  wire       tick,        // one-cycle pulse, e.g. 1 Hz
    output reg  [2:0] ns_light,    // {red, yellow, green}
    output reg  [2:0] ew_light
);
    localparam [2:0] RED    = 3'b100,
                     YELLOW = 3'b010,
                     GREEN  = 3'b001;

    localparam [2:0] S_NS_GREEN  = 3'd0,
                     S_NS_YELLOW = 3'd1,
                     S_ALL_RED_1 = 3'd2,
                     S_EW_GREEN  = 3'd3,
                     S_EW_YELLOW = 3'd4,
                     S_ALL_RED_2 = 3'd5;

    reg [2:0]  state, next_state;
    reg [31:0] timer;
    reg [31:0] duration;
    wire       state_done = tick & (timer >= duration - 1);

    // --- State register + timer ---
    always @(posedge clk) begin
        if (rst) begin
            state <= S_NS_GREEN;
            timer <= 32'd0;
        end else if (state_done) begin
            state <= next_state;
            timer <= 32'd0;
        end else if (tick) begin
            timer <= timer + 32'd1;
        end
    end

    // --- Next-state logic ---
    always @* begin
        case (state)
            S_NS_GREEN:  next_state = S_NS_YELLOW;
            S_NS_YELLOW: next_state = S_ALL_RED_1;
            S_ALL_RED_1: next_state = S_EW_GREEN;
            S_EW_GREEN:  next_state = S_EW_YELLOW;
            S_EW_YELLOW: next_state = S_ALL_RED_2;
            S_ALL_RED_2: next_state = S_NS_GREEN;
            default:     next_state = S_NS_GREEN;
        endcase
    end

    // --- Duration per state ---
    always @* begin
        case (state)
            S_NS_GREEN, S_EW_GREEN:   duration = GREEN_TICKS;
            S_NS_YELLOW, S_EW_YELLOW: duration = YELLOW_TICKS;
            default:                  duration = RED_TICKS;
        endcase
    end

    // --- Moore outputs: depend on state only ---
    always @* begin
        case (state)
            S_NS_GREEN:  begin ns_light = GREEN;  ew_light = RED;    end
            S_NS_YELLOW: begin ns_light = YELLOW; ew_light = RED;    end
            S_EW_GREEN:  begin ns_light = RED;    ew_light = GREEN;  end
            S_EW_YELLOW: begin ns_light = RED;    ew_light = YELLOW; end
            default:     begin ns_light = RED;    ew_light = RED;    end
        endcase
    end
endmodule
