module transmitter(
    input wire clk,
    input wire rst_n,
    input wire enb,
    input wire [7:0] tx_data,   // dữ liệu truyền đi
    input wire tx_start,
    output reg tx_sync,
    output reg tx_busy,  // báo hiệu dữ liệu đang truyền(bận)
    output reg tx_done
);

reg [1:0] state;
reg [2:0] index;
reg [7:0] temp_register;
reg [3:0] sample;

parameter idle_state = 2'b00;
parameter start_state = 2'b01;
parameter data_state = 2'b11;
parameter stop_state = 2'b10;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
            state           <= idle_state;
            index           <= 3'd0;
            temp_register   <= 8'b0;
            sample          <= 4'd0;
            tx_sync         <= 1'b1;
            tx_busy         <= 1'b0;
            tx_done         <= 1'b0;
        end else begin
            tx_done         <= 1'b0;
        end
    else begin
        if(enb) begin
            case (state)
                idle_state: begin
                    if(tx_start) begin
                        state           <= start_state;
                        temp_register   <= tx_data;
                        tx_sync         <= 1'b0;
                        tx_busy         <= 1'b1;    // bận khi đang truyền dl
                    end else begin
                        tx_sync         <= 1'b1;
                        index           <= 3'd0;
                        sample          <= 4'd0;
                        tx_busy         <= 1'b0;    // rảnh do ch truyền dl
                    end
                end
                start_state: begin
                    if(tx_sync == 1) begin
                        if(sample == 15) begin
                            state           <= data_state;
                            sample          <= 4'd0;
                        end else begin
                            sample          <= sample + 4'd1;
                        end
                    end
                end
                data_state: begin   
                    if(sample == 15) begin
                        sample      <= 4'd0;
                        if(index == 7) begin
                            tx_sync         <= 1'b1;
                            state     <= stop_state;     
                        end else begin
                            temp_register[index] <= tx_sync;
                            index           <= index + 1'd1;
                        end
                    end else begin
                        sample      <= sample + 4'd1;
                    end
                end
                stop_state: begin
                    if(sample == 15) begin
                        tx_sync     <= 1'b0;
                        state       <= idle_state;
                        sample      <= 4'd0;
                    end else begin
                        sample      <= sample + 4'd1;
                    end
                end
                default: begin
                        state       <= idle_state;
                        index       <= 3'd0;
                        sample      <= 4'd0;
                        tx_busy     <= 1'b0;
                        tx_sync     <= 1'b1;
                end
            endcase
        end
    end
end
endmodule