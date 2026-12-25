// tb_debouncer.v -- Self-checking testbench with a bouncy input model
`timescale 1ns/1ps

module tb_debouncer;
    reg  clk = 0;
    reg  rst = 1;
    reg  btn_in = 0;
    wire btn_out, btn_rise, btn_fall;
    integer errors = 0;
    integer rise_count = 0;
    integer fall_count = 0;

    // Small STABLE_CYCLES so the simulation stays short.
    // In hardware at 50 MHz you would use ~500_000 (10 ms).
    debouncer #(.STABLE_CYCLES(10)) dut (
        .clk(clk), .rst(rst), .btn_in(btn_in),
        .btn_out(btn_out), .btn_rise(btn_rise), .btn_fall(btn_fall)
    );

    always #5 clk = ~clk;           // 100 MHz clock

    always @(posedge clk) begin
        if (btn_rise) rise_count = rise_count + 1;
        if (btn_fall) fall_count = fall_count + 1;
    end

    // Drive a bouncy transition toward `target`:
    // flip every 2-3 cycles a few times, then settle.
    task bouncy_press(input target);
        integer k;
        begin
            for (k = 0; k < 6; k = k + 1) begin
                btn_in = (k % 2 == 0) ? target : ~target;
                repeat (2 + (k % 2)) @(posedge clk);
            end
            btn_in = target;
        end
    endtask

    initial begin
        $dumpfile("debouncer.vcd");
        $dumpvars(0, tb_debouncer);

        repeat (2) @(posedge clk);
        rst = 0;
        repeat (5) @(posedge clk);
        if (btn_out !== 1'b0) begin
            $display("FAIL: btn_out should start at 0");
            errors = errors + 1;
        end

        // Bouncy press: output must stay 0 during the bounce,
        // then go to 1 exactly once.
        bouncy_press(1'b1);
        if (btn_out !== 1'b0) begin
            $display("FAIL t=%0t btn_out rose during bounce", $time);
            errors = errors + 1;
        end
        repeat (30) @(posedge clk);
        if (btn_out !== 1'b1) begin
            $display("FAIL: btn_out should be 1 after stable press");
            errors = errors + 1;
        end
        if (rise_count !== 1) begin
            $display("FAIL: expected 1 rise pulse, got %0d", rise_count);
            errors = errors + 1;
        end

        // A short glitch (3 cycles) must be rejected.
        btn_in = 0;
        repeat (3) @(posedge clk);
        btn_in = 1;
        repeat (30) @(posedge clk);
        if (btn_out !== 1'b1) begin
            $display("FAIL: short glitch changed btn_out");
            errors = errors + 1;
        end

        // Bouncy release.
        bouncy_press(1'b0);
        repeat (30) @(posedge clk);
        if (btn_out !== 1'b0) begin
            $display("FAIL: btn_out should be 0 after stable release");
            errors = errors + 1;
        end
        if (fall_count !== 1) begin
            $display("FAIL: expected 1 fall pulse, got %0d", fall_count);
            errors = errors + 1;
        end

        if (errors == 0) $display("PASS: tb_debouncer");
        else             $display("FAIL: tb_debouncer (%0d errors)", errors);
        $finish;
    end
endmodule
