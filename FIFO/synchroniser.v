module synchroniser(
    input clk_dst,
    input async_in,
    output reg sync_out
);

reg sync_ff1;
always @ (posedge clk_dst) begin
    sync_ff1<=async_in;
    sync_out<=sync_ff1;
end
endmodule