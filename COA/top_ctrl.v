module riscv_rtype_top(
  input clk,
  input rst
);
  
  wire [31:0] pc_current, instr;
  wire [31:0] src_a, src_b, alu_res;
  reg  [3:0]  alu_ctrl;

  
  pc u_pc (.clk(clk), .rst(rst), .pc_out(pc_current));
  imem u_imem (.addr(pc_current), .instr(instr));

  wire [6:0] opcode = instr[6:0];
    wire [4:0] rd     = instr[11:7];
    wire [2:0] funct3 = instr[14:12];
    wire [4:0] rs1    = instr[19:15];
    wire [4:0] rs2    = instr[24:20];
    wire [6:0] funct7 = instr[31:25];

  always @ (*) begin
    if(opcode==7'b0110011) begin //R type ALU
      case({funct7[5],funct3})
        4'b0_000: alu_ctrl = 4'b0000; // ADD
		4'b1_000: alu_ctrl = 4'b0001; // SUB
		4'b0_111: alu_ctrl = 4'b0010; // AND
        4'b0_110: alu_ctrl = 4'b0011; // OR
 		4'b0_100: alu_ctrl = 4'b0100; // XOR
        default:  alu_ctrl = 4'b0000;
      endcase
    end
    else begin
      alu_ctrl=4'b0000;
    end
  end
  
  wire reg_we=(opcode==7'b0110011); //write back enable only for R type
        
  reg_file u_rf(.clk(clk),
                .we(reg_we),
                .rs1(rs1),
                .rs2(rs2),
                .rd(rd),
                .wd (alu_res),
        		.rd1(src_a),
        		.rd2(src_b)
    );
  
  alu_32bit u_alu (
        .a       (src_a),
        .b       (src_b),
        .alu_ctrl(alu_ctrl),
        .result  (alu_res)
    );
endmodule
                
                
