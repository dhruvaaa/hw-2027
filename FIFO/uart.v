// Code your design here
module uart_tx #(
  parameter CLKS_PER_BIT=434
)(
   input  wire       clk,
    input  wire       rst_n,      // Active-low synchronous reset
    input  wire       tx_start,   // Pulse high for 1 clock to start transmission
    input  wire [7:0] tx_data,    // Byte to transmit
    output reg        tx,         // Serial TX output line (idles high)
    output reg        tx_busy     // High while transmitting
);
  localparam [1:0] IDLE  = 2'b00,
                     START = 2'b01,
                     DATA  = 2'b10,
                     STOP  = 2'b11;
  reg[1:0] state;
  reg[15:0] clk_cnt; // Counts clock ticks per bit
  reg[2:0] bit_idx;// Tracks which of the 8 bits (0 to 7) is being sent
  reg[7:0] data_reg;// Latched copy of tx_data
  always @ (posedge clk) begin
    if(!rst_n) begin
      tx       <=1'b1;
      tx_busy  <=1'b0;
      state    <=IDLE;
      clk_cnt  <= 16'd0;
      bit_idx  <= 3'd0;
      data_reg <= 8'd0;
    end
    else begin
      case(state)
        IDLE: begin
          tx<= 1'b1;
          clk_cnt<=16'd0;
          bit_idx<=3'd0;
          if(tx_start)begin
            state<=START;
            tx_busy<=1'b1;
            data_reg<=tx_data;
          end
          else begin
            tx_busy<=1'b0;
          end
        end
        START: begin
            tx <=1'b0;
            if(clk_cnt<CLKS_PER_BIT-1)begin
              clk_cnt<=clk_cnt+16'd1;
            end
          else begin
            clk_cnt<=16'd0;
            state<=DATA;
          end
        end
        DATA: begin
          tx<=data_reg[bit_idx];
          if(clk_cnt<CLKS_PER_BIT-1)begin
            clk_cnt<=clk_cnt+16'd1;
          end
          else begin
            clk_cnt<=16'd0;
            if(bit_idx<3'd7)begin
              bit_idx<=bit_idx+3'd1;
            end
            else begin
              bit_idx <=3'd0;
              state<=STOP;
            end
          end
        end
        STOP: begin
          tx<=1'b1;
          if(clk_cnt<CLKS_PER_BIT-1) begin
            clk_cnt<=clk_cnt+16'd1;
          end
          else begin
            clk_cnt<=16'd0;
            tx_busy<=1'b0;
            state<=IDLE;
          end
        end
        default: state<=IDLE;
      endcase
    end
  end
endmodule
              
              
              

      
    
