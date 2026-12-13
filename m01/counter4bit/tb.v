module tb;
  reg clk,en,rst;
  wire [3:0]s;
  
  counter4bit c1(.clk(clk), .en(en), .rst(rst), .s(s));
  initial begin
    $monitor("t=%0t | rst=%b | en=%b | s=%b (%0d)", $time, rst, en, s, s);
    
    rst = 0; clk = 0; en = 0; #5; 
    rst = 1; en = 1;            
    
    #200;                       
    $finish;

  end
  always #5 clk=~clk; 
endmodule
