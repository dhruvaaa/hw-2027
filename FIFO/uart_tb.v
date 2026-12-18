`timescale 1ns / 1ps

module uart_tx_tb;

    // Parameters (50 MHz clock -> 20 ns period)
    localparam CLK_PERIOD   = 20;
    localparam CLKS_PER_BIT = 434;
    localparam BIT_PERIOD   = CLK_PERIOD * CLKS_PER_BIT;

    // Testbench signals
    reg        clk;
    reg        rst_n;
    reg        tx_start;
    reg  [7:0] tx_data;
    wire       tx;
    wire       tx_busy;

    // Instantiate DUT
    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .tx_start (tx_start),
        .tx_data  (tx_data),
        .tx       (tx),
        .tx_busy  (tx_busy)
    );

    // 50 MHz Clock Generation
    initial clk = 1'b0;
    always #(CLK_PERIOD / 2) clk = ~clk;

    // Task to send a byte and verify sampled output in parallel
    task send_and_check;
        input [7:0] expected_byte;
        reg   [7:0] sampled_byte;
        integer i;
        begin
            // 1. Trigger transmission
            @(negedge clk);
            tx_data  = expected_byte;
            tx_start = 1'b1;
            @(negedge clk);
            tx_start = 1'b0;

            // 2. Wait for start bit falling edge
            @(negedge tx);

            // 3. Move to middle of start bit and verify it is 0
            #(BIT_PERIOD / 2);
            if (tx !== 1'b0) begin
                $display("ERROR: Start bit was not 0!");
            end

            // 4. Sample all 8 data bits in the middle of each bit period
            for (i = 0; i < 8; i = i + 1) begin
                #(BIT_PERIOD);
                sampled_byte[i] = tx;
            end

            // 5. Move to middle of stop bit and verify it is 1
            #(BIT_PERIOD);
            if (tx !== 1'b1) begin
                $display("ERROR: Stop bit was not 1!");
            end

            // 6. Compare rebuilt byte against expected byte
            if (sampled_byte === expected_byte) begin
                $display("[PASS] Sent: 0x%02h | Sampled: 0x%02h", expected_byte, sampled_byte);
            end else begin
                $display("[FAIL] Sent: 0x%02h | Sampled: 0x%02h", expected_byte, sampled_byte);
            end

            // Wait until DUT finishes stop bit and drops tx_busy
            wait (tx_busy == 1'b0);
            #(BIT_PERIOD);
        end
    endtask

    // Main Stimulus
    initial begin
        // Dump waves for GTKWave / simulator viewing
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, uart_tx_tb);

        // Initialize and apply reset
        rst_n    = 1'b0;
        tx_start = 1'b0;
        tx_data  = 8'h00;
        #(CLK_PERIOD * 5);
        rst_n    = 1'b1;
        #(CLK_PERIOD * 5);

        // Run test vectors from Day 18 plan
        send_and_check(8'h55);
        send_and_check(8'hA3);

        $display("Simulation complete.");
        $finish;
    end

endmodule
