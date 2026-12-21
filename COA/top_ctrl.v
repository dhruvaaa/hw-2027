module riscv_rtype_top(
  input clk,
  input rst
);
  
  wire [31:0] pc_current, pc_next, pc_plus_4, pc_branch, instr;
  wire [31:0] src_a, src_b, imm_ext, alu_b, alu_res, mem_rd, wd_final;
  reg  [3:0]  alu_ctrl;
  wire        RegWrite, ALUSrc, MemRead, MemWrite, MemToReg, Branch, zero, PCSrc;
  
  assign pc_plus_4 = pc_current + 32'd4;
  assign pc_branch = pc_current + imm_ext;
  assign PCSrc     = Branch & zero;
  assign pc_next   = (PCSrc) ? pc_branch : pc_plus_4;
  
  pc u_pc (.clk(clk), .rst(rst), .pc_next(pc_next), .pc_out(pc_current));
  imem u_imem (.addr(pc_current), .instr(instr));

  wire [6:0] opcode = instr[6:0];
  wire [4:0] rd     = instr[11:7];
  wire [2:0] funct3 = instr[14:12];
  wire [4:0] rs1    = instr[19:15];
  wire [4:0] rs2    = instr[24:20];
  wire [6:0] funct7 = instr[31:25];

    control_unit u_ctrl (
        .opcode  (opcode),
        .funct3  (funct3),
        .funct7_5(funct7[5]),
        .RegWrite(RegWrite),
        .ALUSrc  (ALUSrc),
        .MemRead (MemRead),
        .MemWrite(MemWrite),
        .MemToReg(MemToReg),
        .Branch  (Branch),
        .alu_ctrl(alu_ctrl)
    );
  
      imm_gen u_imm (
        .instr  (instr),
        .imm_ext(imm_ext)
    );     
  reg_file u_rf(.clk(clk),
                .we(RegWrite),
                .rs1(rs1),
                .rs2(rs2),
                .rd(rd),
                .wd (wd_final),
        		.rd1(src_a),
        		.rd2(src_b)
    );

    assign alu_b = (ALUSrc) ? imm_ext : src_b;
  
  alu_32bit u_alu (
        .a       (src_a),
        .b       (alu_b),
        .alu_ctrl(alu_ctrl),
        .result  (alu_res)
    );
  assign zero = (alu_res == 32'd0);
  dmem u_dmem (
        .clk     (clk),
        .MemRead (MemRead),
        .MemWrite(MemWrite),
        .addr    (alu_res),
        .wd      (src_b),
        .rd      (mem_rd)
    );
  assign wd_final = (MemToReg) ? mem_rd : alu_res;

endmodule
                
                
