// Code your design here
module alu_8bit(
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [2:0] opcode,
    output reg  [7:0] result,
    output reg        zero,
    output reg        carry,
    output reg        overflow
);
  reg [7:0]next_result;
  reg next_carry;
  reg next_overflow;
  wire [8:0]sum_ext;
  wire [8:0]diff_ext;
  wire next_zero;
  
  assign sum_ext={1'b0,a}+{1'b0,b};
  assign diff_ext={1'b0,a}-{1'b0,b};
  
  //Combinational logic
  always @ (*) begin
    next_result   = 8'b0;
    next_carry    = 1'b0;
    next_overflow = 1'b0;
    
    case(opcode)
      3'b000:
        begin //ADD
          next_result = sum_ext[7:0];
          next_carry = sum_ext[8];
          next_overflow= (a[7]==b[7] && next_result[7]!=a[7]);
        end
      3'b001: begin //BORROW
                next_result   = diff_ext[7:0];
                next_carry    = diff_ext[8]; 
              
                next_overflow = (a[7] != b[7]) && (next_result[7] != a[7]);
            end
      3'b010: begin // AND
                next_result = a & b;
            end

      3'b011: begin // OR
                next_result = a | b;
            end

      3'b100: begin // XOR
                next_result = a ^ b;
            end

      3'b101: begin // SLT (Signed Set Less Than)
                next_result = ($signed(a) < $signed(b)) ? 8'd1 : 8'd0;
            end

            default: begin
                next_result = 8'b0;
            end
    endcase
  end
  
  assign next_zero = (next_result == 8'b0);

  
  //Sequential code
  always @ (posedge clk) begin
      if(rst)
        begin
          result<=8'b0;
          zero     <= 1'b1;
          carry    <= 1'b0;
          overflow <= 1'b0;
        end
    else begin
      result<=next_result[7:0];
      zero<=next_zero;
      overflow<=next_overflow;
      carry<=next_carry;
    end
  end
endmodule
