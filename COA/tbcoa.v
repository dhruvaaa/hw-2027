`timescale 1ns/1ps

module tb_riscv;
    reg clk;
    reg rst;

    // Instantiate your updated top module
    riscv_rtype_top uut (
        .clk(clk),
        .rst(rst)
    );

    // 10ns clock period (100 MHz)
    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_riscv);

        // Initialize & Apply Reset
        clk = 0;
        rst = 1;
        #12;
        rst = 0;

        // Monitor execution each cycle
        $display("Time\tPC\t\tinstr\t\tx1\tx2\tx3\tx4\tdmem[0]\tPCSrc");
        $monitor("%0t\t0x%02h\t%h\t%0d\t%0d\t%0d\t%0d\t%0d\t%b",
                 $time,
                 uut.pc_current,
                 uut.instr,
                 uut.u_rf.regs[1],
                 uut.u_rf.regs[2],
                 uut.u_rf.regs[3],
                 uut.u_rf.regs[4],
                 uut.u_dmem.ram[0],
                 uut.PCSrc);

        // Run for 8 clock cycles (80ns)
        #80;

        // Self-checking assertions
        $display("\n--- Verification Summary ---");
        if (uut.u_rf.regs[3] === 32'd8 && uut.u_rf.regs[4] === 32'd8 && uut.pc_current === 32'h20)
            $display("PASS: x3 = %0d, x4 = %0d, and branch was taken!", uut.u_rf.regs[3], uut.u_rf.regs[4]);
        else
            $display("FAIL: x3 = %0d, x4 = %0d, final PC = 0x%02h", uut.u_rf.regs[3], uut.u_rf.regs[4], uut.pc_current);

        $finish;
    end
endmodule
