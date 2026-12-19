module control_unit(input [6:0] opcode,
                    input [2:0]funct3,
                    input funct7_5,
                    output reg       RegWrite,  // Register write enable
                    output reg       ALUSrc,    // ALU input 2 source rs2vim
					output reg       MemRead,   // Memory read enable
					output reg       MemWrite,  // Memory write enable
					output reg       MemToReg,  // ALU or memory to register
					output reg       Branch,    // Branch enable
					output reg [3:0] alu_ctrl   // ALU operation select
                   );
  reg [1:0] ALUOp; //00 add 01 sub 10 take the funct bit to decide
  always @(*) begin
        RegWrite = 0; ALUSrc = 0; MemRead = 0;
        MemWrite = 0; MemToReg = 0; Branch = 0; ALUOp = 2'b00;
    case (opcode)
        7'b0110011: begin RegWrite = 1; ALUOp = 2'b10; end // R-type
      	7'b0010011: begin RegWrite = 1; ALUSrc = 1; ALUOp = 2'b00; end //addi
        7'b0000011: begin RegWrite = 1; ALUSrc = 1; MemRead = 1; MemToReg = 1; ALUOp = 2'b00; end // lw
      7'b0100011: begin ALUSrc = 1; MemWrite = 1; ALUOp = 2'b00; end // sw
      7'b1100011: begin Branch = 1; ALUOp = 2'b01; end // beq 
    endcase
  end
  
  always @ (*) begin
    case(ALUOp)
      2'b00: alu_ctrl=4'b0000; //ADD
      2'b01: alu_ctrl=4'b0001;
      2'b10:begin
        case({funct7_5,funct3})
          4'b0_000:alu_ctrl=4'b0000;
          4'b1_000: alu_ctrl = 4'b0001; // SUB
          4'b0_111: alu_ctrl = 4'b0010; // AND
          4'b0_110: alu_ctrl = 4'b0011; // OR
          4'b0_100: alu_ctrl = 4'b0100; // XOR
          default:  alu_ctrl = 4'b0000;
        endcase
      end
      default: alu_ctrl=4'b0000;
    endcase
  end
endmodule