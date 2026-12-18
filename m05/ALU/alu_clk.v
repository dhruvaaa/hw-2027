module alu_8_bit #(
    parameter WIDTH = 8
)(
    input  wire             clk,
    input  wire             rst,
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire [2:0]       opcode,
    output reg  [WIDTH-1:0] result,
    output reg              zero,
    output reg              carry,
    output reg              overflow
);

    reg  [WIDTH-1:0] next_result;
    reg              next_carry;
    reg              next_overflow;
    wire [WIDTH:0]   sum_ext;
    wire [WIDTH:0]   diff_ext;
    wire             next_zero;

    assign sum_ext  = {1'b0, a} + {1'b0, b};
    assign diff_ext = {1'b0, a} - {1'b0, b};

    always @(*) begin
        next_result   = {WIDTH{1'b0}};
        next_carry    = 1'b0;
        next_overflow = 1'b0;

        case (opcode)
            3'b000: begin // ADD
                next_result   = sum_ext[WIDTH-1:0];
                next_carry    = sum_ext[WIDTH];
                next_overflow = (a[WIDTH-1] == b[WIDTH-1]) && (next_result[WIDTH-1] != a[WIDTH-1]);
            end

            3'b001: begin // SUB
                next_result   = diff_ext[WIDTH-1:0];
                next_carry    = diff_ext[WIDTH];
                next_overflow = (a[WIDTH-1] != b[WIDTH-1]) && (next_result[WIDTH-1] != a[WIDTH-1]);
            end

            3'b010: next_result = a & b; // AND
            3'b011: next_result = a | b; // OR
            3'b100: next_result = a ^ b; // XOR
            3'b101: next_result = ($signed(a) < $signed(b)) ? {{(WIDTH-1){1'b0}}, 1'b1} : {WIDTH{1'b0}}; // SLT

            default: next_result = {WIDTH{1'b0}};
        endcase
    end

    assign next_zero = (next_result == {WIDTH{1'b0}});

    always @(posedge clk) begin
        if (rst) begin
            result   <= {WIDTH{1'b0}};
            zero     <= 1'b1;
            carry    <= 1'b0;
            overflow <= 1'b0;
        end else begin
            result   <= next_result;
            zero     <= next_zero;
            carry    <= next_carry;
            overflow <= next_overflow;
        end
    end

endmodule
