module riscv_rtype_top(
  input clk,
  input rst
);
  

  //IF STAGE
  wire [31:0] pc_current,pc_next,pc_plus_4,instr_if;
  wire        PCSrc_mem;
  wire [31:0] pc_branch_mem;
  
  assign pc_plus_4 = pc_current + 32'd4;
  assign pc_next   = (PCSrc_mem) ? pc_branch_mem : pc_plus_4;

  pc u_pc (
    .clk    (clk),
    .rst    (rst),
    .pc_next(pc_next),
    .pc_out (pc_current)
  );

  imem u_imem (
    .addr (pc_current),
    .instr(instr_if)
  );

  //PIPELINE REGISTER 1: IF/ID

  reg [31:0] if_id_pc;
  reg [31:0] if_id_instr;
  
  always @(posedge clk or posedge rst)begin
    if(rst)begin
      if_id_pc    <=32'd0;
      if_if_instr <=32'd0;
    end
    else begin
      if_id_pc    <=pc_current;
      if_id_instr <= instr_if;
    end
  end

  // ID STAGE
  wire [6:0] opcode_id = if_id_instr[6:0];
  wire [4:0] rd_id     = if_id_instr[11:7];
  wire [2:0] funct3_id = if_id_instr[14:12];
  wire [4:0] rs1_id    = if_id_instr[19:15];
  wire [4:0] rs2_id    = if_id_instr[24:20];
  wire [6:0] funct7_id = if_id_instr[31:25];  

  wire        RegWrite_id, ALUSrc_id, MemRead_id, MemWrite_id, MemToReg_id, Branch_id;
  wire [3:0]  alu_ctrl_id;
  wire [31:0] imm_ext_id, src_a_id, src_b_id;

                // WB stage signals needed for register file write port
  reg         mem_wb_RegWrite;
  reg  [4:0]  mem_wb_rd;
  wire [31:0] wd_final_wb;

    control_unit u_ctrl (
        .opcode  (opcode_id),
        .funct3  (funct3_id),
        .funct7_5(funct7_id[5]),
        .RegWrite(RegWrite_id),
        .ALUSrc  (ALUSrc_id),
        .MemRead (MemRead_id),
        .MemWrite(MemWrite_id),
        .MemToReg(MemToReg_id),
        .Branch  (Branch_id),
        .alu_ctrl(alu_ctrl_id)
    );
  imm_gen u_imm (
    .instr  (if_id_instr),
    .imm_ext(imm_ext_id)
  );

  reg_file u_rf (
    .clk(clk),
    .we (mem_wb_RegWrite), // From MEM/WB
    .rs1(rs1_id),
    .rs2(rs2_id),
    .rd (mem_wb_rd),       // From MEM/WB
    .wd (wd_final_wb),     // From MEM/WB
    .rd1(src_a_id),
    .rd2(src_b_id)
  );


  // PIPELINE REGISTER 2: ID / EX
  // =========================================================================
  reg        id_ex_RegWrite, id_ex_ALUSrc, id_ex_MemRead, id_ex_MemWrite, id_ex_MemToReg, id_ex_Branch;
  reg [3:0]  id_ex_alu_ctrl;
  reg [31:0] id_ex_pc, id_ex_src_a, id_ex_src_b, id_ex_imm_ext;
  reg [4:0]  id_ex_rd;

  always @(posedge clk or posedge rst) begin
    if (rst) begin
      id_ex_RegWrite <= 1'b0;
      id_ex_ALUSrc   <= 1'b0;
      id_ex_MemRead  <= 1'b0;
      id_ex_MemWrite <= 1'b0;
      id_ex_MemToReg <= 1'b0;
      id_ex_Branch   <= 1'b0;
      id_ex_alu_ctrl <= 4'd0;
      id_ex_pc       <= 32'd0;
      id_ex_src_a    <= 32'd0;
      id_ex_src_b    <= 32'd0;
      id_ex_imm_ext  <= 32'd0;
      id_ex_rd       <= 5'd0;
    end else begin
      id_ex_RegWrite <= RegWrite_id;
      id_ex_ALUSrc   <= ALUSrc_id;
      id_ex_MemRead  <= MemRead_id;
      id_ex_MemWrite <= MemWrite_id;
      id_ex_MemToReg <= MemToReg_id;
      id_ex_Branch   <= Branch_id;
      id_ex_alu_ctrl <= alu_ctrl_id;
      id_ex_pc       <= if_id_pc;
      id_ex_src_a    <= src_a_id;
      id_ex_src_b    <= src_b_id;
      id_ex_imm_ext  <= imm_ext_id;
      id_ex_rd       <= rd_id;
    end
  end

  // =========================================================================
  // 3. EX STAGE (Execute & Branch Target Calculation)
  // =========================================================================
  wire [31:0] alu_b_ex     = (id_ex_ALUSrc) ? id_ex_imm_ext : id_ex_src_b;
  wire [31:0] alu_res_ex;
  wire        zero_ex      = (alu_res_ex == 32'd0);
  wire [31:0] pc_branch_ex = id_ex_pc + id_ex_imm_ext;

  alu_32bit u_alu (
    .a       (id_ex_src_a),
    .b       (alu_b_ex),
    .alu_ctrl(id_ex_alu_ctrl),
    .result  (alu_res_ex)
  );


  // PIPELINE REGISTER 3: EX / MEM
  // =========================================================================
  reg        ex_mem_RegWrite, ex_mem_MemRead, ex_mem_MemWrite, ex_mem_MemToReg, ex_mem_Branch;
  reg        ex_mem_zero;
  reg [31:0] ex_mem_pc_branch, ex_mem_alu_res, ex_mem_src_b;
  reg [4:0]  ex_mem_rd;

  always @(posedge clk or posedge rst) begin
    if (rst) begin
      ex_mem_RegWrite  <= 1'b0;
      ex_mem_MemRead   <= 1'b0;
      ex_mem_MemWrite  <= 1'b0;
      ex_mem_MemToReg  <= 1'b0;
      ex_mem_Branch    <= 1'b0;
      ex_mem_zero      <= 1'b0;
      ex_mem_pc_branch <= 32'd0;
      ex_mem_alu_res   <= 32'd0;
      ex_mem_src_b     <= 32'd0;
      ex_mem_rd        <= 5'd0;
    end else begin
      ex_mem_RegWrite  <= id_ex_RegWrite;
      ex_mem_MemRead   <= id_ex_MemRead;
      ex_mem_MemWrite  <= id_ex_MemWrite;
      ex_mem_MemToReg  <= id_ex_MemToReg;
      ex_mem_Branch    <= id_ex_Branch;
      ex_mem_zero      <= zero_ex;
      ex_mem_pc_branch <= pc_branch_ex;
      ex_mem_alu_res   <= alu_res_ex;
      ex_mem_src_b     <= id_ex_src_b;
      ex_mem_rd        <= id_ex_rd;
    end
  end

  // =========================================================================
  // 4. MEM STAGE (Data Memory Access & Branch Decision)
  // =========================================================================
  wire [31:0] mem_rd_mem;

  assign PCSrc_mem     = ex_mem_Branch & ex_mem_zero;
  assign pc_branch_mem = ex_mem_pc_branch;

  dmem u_dmem (
    .clk     (clk),
    .MemRead (ex_mem_MemRead),
    .MemWrite(ex_mem_MemWrite),
    .addr    (ex_mem_alu_res),
    .wd      (ex_mem_src_b),
    .rd      (mem_rd_mem)
  );
  // PIPELINE REGISTER 4: MEM / WB
  // =========================================================================
  reg        mem_wb_MemToReg;
  reg [31:0] mem_wb_mem_rd, mem_wb_alu_res;

  always @(posedge clk or posedge rst) begin
    if (rst) begin
      mem_wb_RegWrite <= 1'b0;
      mem_wb_MemToReg <= 1'b0;
      mem_wb_mem_rd   <= 32'd0;
      mem_wb_alu_res  <= 32'd0;
      mem_wb_rd       <= 5'd0;
    end else begin
      mem_wb_RegWrite <= ex_mem_RegWrite;
      mem_wb_MemToReg <= ex_mem_MemToReg;
      mem_wb_mem_rd   <= mem_rd_mem;
      mem_wb_alu_res  <= ex_mem_alu_res;
      mem_wb_rd       <= ex_mem_rd;
    end
  end

  // =========================================================================
  // 5. WB STAGE (Write Back)
  // =========================================================================
  assign wd_final_wb = (mem_wb_MemToReg) ? mem_wb_mem_rd : mem_wb_alu_res;

endmodule







 