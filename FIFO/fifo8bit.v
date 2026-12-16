// Code your design here
`timescale 1ns/1ps
module sync_fifo_8x8(
  input clk,
  input rst,
  input [7:0]din,
  input wr_en,
  input rd_en,
  output reg [7:0]dout,
  output wire empty,
  output wire full
);
  reg [7:0] mem [0:7]; //8 slots of 8 bit width
  
  reg [3:0]wr_ptr;
  reg [3:0]rd_ptr;
  
  assign empty=(wr_ptr==rd_ptr);
  assign full= (wr_ptr[3] != rd_ptr[3]) && (wr_ptr[2:0]==rd_ptr[2:0]);
  //writing
  always @ (posedge clk)begin
    if(rst)begin
      wr_ptr<=4'b0;
    end
    else if (!full && wr_en)begin
      mem[wr_ptr[2:0]]<=din;
      wr_ptr<=wr_ptr+4'b1;
    end
  end
  //reading
  always @(posedge clk) begin
        if (rst) begin
            rd_ptr <= 4'd0;
          	dout <=8'b0;
        end else if (rd_en && !empty) begin
            dout   <= mem[rd_ptr[2:0]];
            rd_ptr <= rd_ptr + 4'd1;
        end
  end
endmodule
