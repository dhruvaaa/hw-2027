// Code your testbench here
// or browse Examples
`timescale 1ns/1ps

module tb_sync_fifo_8x8;
  	reg        clk;
    reg        rst;
    reg        wr_en;
    reg  [7:0] din;
    wire       full;
    reg        rd_en;
    wire [7:0] dout;
    wire       empty;

    integer i;
    integer errors = 0;
  
  	sync_fifo_8x8 dut (
        .clk   (clk),
        .rst   (rst),
        .wr_en (wr_en),
        .din   (din),
        .full  (full),
        .rd_en (rd_en),
        .dout  (dout),
        .empty (empty)
    );
  	
  	always #5 clk=~clk;
      
    initial begin
      $dumpfile("fifo.vcd");
      $dumpvars(0, tb_sync_fifo_8x8);
      	clk   = 0;
      	rst   = 1;
      	wr_en = 0;
        rd_en = 0;
        din   = 8'd0;
      	@(posedge clk) #1 rst=0;
        //Initial condition
      if (!empty||full)begin
        $display("Fail: Expected empty=1, full=0 after reset");
        errors=errors+1;
      end
      
       $display("--- TEST 1: Filling FIFO ---");
      for(i=0;i<8;i=i+1)begin
        @(negedge clk);
          wr_en=1'b1;
          din=8'hA0+i;
        end
      @(negedge clk);
      wr_en = 0;
      
      if(!full||empty)begin
        $display("FAIL: Expected full=1 after 8 writes");
        errors = errors + 1;
      end else begin
        $display("PASS: FIFO is FULL (wr_ptr=%b, rd_ptr=%b)", dut.wr_ptr, dut.rd_ptr);
        end
      
      @(negedge clk);
      wr_en=1;
      din=8'hFF;
      @(negedge clk);
      wr_en = 0;
      
      if(dut.wr_ptr!=4'b1000)begin
        $display("FAIL: Extra write modified wr_ptr when full!");
        errors=errors+1;
      end else begin
            $display("PASS: Extra write ignored while full");
        end
      $display("--- TEST 2: Draining FIFO ---");
      for(i=0;i<8;i=i+1)begin
        @(negedge clk);
        rd_en=1'b1;
        @(posedge clk);
        #1;
        if(dout!=(8'hA0+i))begin
          $display("FAIL: Read %h, expected %h", dout, 8'hA0 + i);
                errors = errors + 1;
            end
      end
      @(negedge clk);
        rd_en = 0;
      if (!empty || full) begin
            $display("FAIL: Expected empty=1 after 8 reads");
            errors = errors + 1;
        end else begin
            $display("PASS: FIFO is EMPTY (wr_ptr=%b, rd_ptr=%b)", dut.wr_ptr, dut.rd_ptr);
        end
      if (dut.rd_ptr != 4'b1000 || dout !== 8'hA7) begin
            $display("FAIL: Extra read modified rd_ptr or dout when empty!");
            errors = errors + 1;
        end else begin
            $display("PASS: Extra read ignored while empty");
        end
      $display("Simultaneous read and write");
      @(negedge clk);
        wr_en = 1;
        din   = 8'h55;
        @(negedge clk);
        wr_en = 0;
      @(negedge clk);
        wr_en = 1;
        rd_en = 1;
        din   = 8'h66;

        @(posedge clk);
        #1;
        wr_en = 0;
        rd_en = 0;

        if (dout !== 8'h55 || empty || full) begin
            $display("FAIL: Simultaneous R/W failed. dout=%h, empty=%b, full=%b", dout, empty, full);
            errors = errors + 1;
        end else begin
            $display("PASS: Simultaneous R/W read 0x55 while storing 0x66 (wr_ptr=%b, rd_ptr=%b)", dut.wr_ptr, dut.rd_ptr);
        end

        // Summary
        #20;
        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("COMPLETED WITH %0d ERRORS.", errors);

        $finish;

    end
endmodule
