module imem(
  input [31:0] addr,
  output [31:0] instr
);
  reg [31:0]rom[0:63];
  initial begin
    $readmemh("program.hex",rom);
  end
  
  assign instr = rom[addr[31:2]]; //31:2 divides the addr given by PC by 4 
  								// to negaate the effect of PC adding 4 									// every cycle for finding next address
endmodule
