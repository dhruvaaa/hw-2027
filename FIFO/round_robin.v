module round_robin_arbiter(
    input clk,
    input rst,
    input [3:0]req,
    output reg grant
);
reg [1:0]last_grant;
integer i;
integer idx;
reg found;

always @ (*)begin
    found=1'b0;
    grant=4'd0;

    for(i=1;i<=4;i=i+1)begin
        idx=(last_grant+i) %4

     if(!found && req[idx])begin
        grant[idx]==1'b1;
        found=1'b1;
     end
    end
end

    always @(posedge clk or posedge rst) begin
        if (rst)
            last_grant <= 2'd3;
        else if (|grant) begin
            case (grant)
                4'b0001: last_grant <= 2'd0;
                4'b0010: last_grant <= 2'd1;
                4'b0100: last_grant <= 2'd2;
                4'b1000: last_grant <= 2'd3;
                default: last_grant <= last_grant;
            endcase
        end
    end

endmodule