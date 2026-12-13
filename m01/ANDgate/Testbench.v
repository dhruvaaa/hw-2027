// Code your testbench here
// or browse Examples
module tb;
  reg a,b;
  wire c;
  
  AND c1(.a(a),.b(b),.c(c));
  initial begin
    a = 0; b = 0; #5;
    $display("a=%b | b=%b | c=%b", a, b, c);
    
    a = 0; b = 1; #5;
    $display("a=%b | b=%b | c=%b", a, b, c);
    
    a = 1; b = 0; #5;
    $display("a=%b | b=%b | c=%b", a, b, c);
    
    a = 1; b = 1; #5;
    $display("a=%b | b=%b | c=%b", a, b, c);
    
    #5; $finish;
  end
endmodule
    
    
    
