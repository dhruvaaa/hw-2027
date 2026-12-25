module gray_counter (
    input  wire clk,
    input  wire rst,
    output reg  [2:0] gray
);

    reg [2:0] binary;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            binary <= 3'b000;
            gray   <= 3'b000;
        end
        else begin
            binary <= binary + 1'b1;
            gray   <= (binary + 1'b1) ^ ((binary + 1'b1) >> 1);
        end
    end

endmodule