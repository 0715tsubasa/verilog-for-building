// tb_counter.v -- Self-checking testbench for counter.v
`timescale 1ns/1ps

module tb_counter;
    reg        clk = 0;
    reg        rst = 1;
    reg        enable = 0;
    wire [3:0] count;
    wire       tick;
    integer    errors = 0;
    integer    i;

    counter #(.WIDTH(4)) dut (
        .clk(clk), .rst(rst), .enable(enable),
        .count(count), .tick(tick)
    );

    always #5 clk = ~clk;           // 100 MHz clock

    task check(input [3:0] expected);
        begin
            if (count !== expected) begin
                $display("FAIL t=%0t count=%0d expected=%0d",
                         $time, count, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("counter.vcd");
        $dumpvars(0, tb_counter);

        // Hold reset for two cycles
        repeat (2) @(posedge clk);
        #1 check(0);
        rst = 0;

        // Count 0 -> 15 with enable high
        enable = 1;
        for (i = 1; i <= 15; i = i + 1) begin
            @(posedge clk); #1 check(i[3:0]);
        end

        // tick must be high while count == 15 and enable == 1
        if (tick !== 1'b1) begin
            $display("FAIL t=%0t tick should be 1 at count=15", $time);
            errors = errors + 1;
        end

        // Wrap around 15 -> 0
        @(posedge clk); #1 check(0);

        // Freeze: enable low holds the value
        @(posedge clk); #1 check(1);
        enable = 0;
        repeat (3) @(posedge clk);
        #1 check(1);

        // Synchronous reset mid-count
        enable = 1;
        repeat (2) @(posedge clk);
        rst = 1;
        @(posedge clk); #1 check(0);

        if (errors == 0) $display("PASS: tb_counter");
        else             $display("FAIL: tb_counter (%0d errors)", errors);
        $finish;
    end
endmodule
