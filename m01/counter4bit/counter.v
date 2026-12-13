module counter4bit (input clk,en,rst, output reg [3:0]s);
  always @ (posedge clk or negedge rst)
    if(!rst)
      s<=4'b0;
    else if (en)
      s<=s+4'b0001;

endmodule
