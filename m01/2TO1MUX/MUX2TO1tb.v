module tb;
  reg a,b,sel;
  wire s;
  
  mux2to1 c1(.a(a),.b(b),.sel(sel),.s(s));
  initial begin
    sel= 0 ;a = 1; b = 0; #5;
    $display("a=%b | b=%b | sel= %b | s=%b", a, b, sel, s);
    sel=1; #5;
    $display("a=%b | b=%b | sel= %b | s=%b", a, b, sel, s);
    #5; $finish;
  end
endmodule
