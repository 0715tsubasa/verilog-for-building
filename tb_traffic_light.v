// tb_traffic_light.v -- Self-checking testbench for traffic_light.v
`timescale 1ns/1ps

module tb_traffic_light;
    reg        clk = 0;
    reg        rst = 1;
    reg        tick = 0;
    wire [2:0] ns_light, ew_light;
    integer    errors = 0;

    localparam [2:0] RED = 3'b100, YELLOW = 3'b010, GREEN = 3'b001;

    // Short durations so two full cycles fit in a quick simulation.
    traffic_light #(
        .GREEN_TICKS(4), .YELLOW_TICKS(2), .RED_TICKS(1)
    ) dut (
        .clk(clk), .rst(rst), .tick(tick),
        .ns_light(ns_light), .ew_light(ew_light)
    );

    always #5 clk = ~clk;

    // Safety invariant, checked every cycle:
    // both roads must never be non-red at the same time.
    always @(posedge clk) begin
        if (!rst && ns_light !== RED && ew_light !== RED) begin
            $display("FAIL t=%0t both roads non-red: ns=%b ew=%b",
                     $time, ns_light, ew_light);
            errors = errors + 1;
        end
    end

    task step_tick;
        begin
            @(negedge clk) tick = 1;
            @(negedge clk) tick = 0;
        end
    endtask

    task expect_lights(input [2:0] ns, input [2:0] ew,
                       input [127:0] label);
        begin
            if (ns_light !== ns || ew_light !== ew) begin
                $display("FAIL %0s: ns=%b ew=%b expected ns=%b ew=%b",
                         label, ns_light, ew_light, ns, ew);
                errors = errors + 1;
            end else begin
                $display("  ok  %0s: ns=%b ew=%b", label, ns, ew);
            end
        end
    endtask

    integer cycle;
    initial begin
        $dumpfile("traffic_light.vcd");
        $dumpvars(0, tb_traffic_light);

        repeat (2) @(posedge clk);
        rst = 0;
        #1 expect_lights(GREEN, RED, "NS green   ");

        for (cycle = 0; cycle < 2; cycle = cycle + 1) begin
            repeat (4) step_tick;   // GREEN_TICKS
            #1 expect_lights(YELLOW, RED, "NS yellow  ");
            repeat (2) step_tick;   // YELLOW_TICKS
            #1 expect_lights(RED, RED,    "all red    ");
            repeat (1) step_tick;   // RED_TICKS
            #1 expect_lights(RED, GREEN,  "EW green   ");
            repeat (4) step_tick;
            #1 expect_lights(RED, YELLOW, "EW yellow  ");
            repeat (2) step_tick;
            #1 expect_lights(RED, RED,    "all red    ");
            repeat (1) step_tick;
            #1 expect_lights(GREEN, RED,  "NS green   ");
        end

        if (errors == 0) $display("PASS: tb_traffic_light");
        else             $display("FAIL: tb_traffic_light (%0d errors)", errors);
        $finish;
    end
endmodule
