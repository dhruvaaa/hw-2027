module dmem (
    input  wire        clk,
    input  wire        MemRead,
    input  wire        MemWrite,
    input  wire [31:0] addr,
    input  wire [31:0] wd,
    output wire [31:0] rd
);
    reg [31:0] ram [0:63];

    always @(posedge clk) begin
        if (MemWrite)
            ram[addr[7:2]] <= wd;
    end

    assign rd = (MemRead) ? ram[addr[7:2]] : 32'd0;
endmodule