module receiver(
    input wire          clk,
    input wire          rst_n,
    input wire          rx,
    input wire          enb,
    output reg [7:0]    data_out,
    output reg          data_valid,
    output reg          fram_err
);

reg [7:0] temp_register;
reg [2:0] index;
reg [3:0] sample;
reg [1:0] state;

reg rx_ff1, rx_sync;

localparam start_state      = 2'b00;
localparam data_out_state   = 2'b01;
localparam stop_state       = 2'b10;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        rx_ff1  <= 1'b1;
        rx_sync <= 1'b1;
    end else begin
        rx_ff1  <= rx;
        rx_sync <= rx_ff1;
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        state           <= start_state;
        sample          <= 4'd0;
        index           <= 3'd0;
        temp_register   <= 8'b0;
        data_out        <= 8'b0;
        data_valid      <= 1'b0;
        fram_err        <= 1'b0;
    end else begin
        data_valid <= 1'b0;
    end
    else begin
        if(enb) begin
            case(state)
                start_state: begin
                    if(rx_sync == 0) begin
                        if(sample == 4'd7) begin
                            state   <= data_out_state;
                        end else begin
                            sample  <= sample + 4'd1;
                        end
                    end else begin
                        sample  <= 4'd0;
                    end
                end
                data_out_state: begin
                    if(sample == 4'd15) begin
                        sample  <= 4'd0;
                        rx_sync <= temp_register[index];
                        index   <= index + 3'd1;
                        if(index == 7) begin
                            state <= stop_state;
                        end
                    end else begin
                        sample  <= sample + 4'd1;
                    end

                end
                stop_state: begin
                    if(sample == 15) begin
                        state       <= start_state; 
                        sample      <= 4'd0;
                        if(rx_sync == 1) begin
                            data_out    <= temp_register;
                            data_valid  <= 1'b1;
                            fram_err    <= 1'b1;    //hop le
                        end else begin
                            fram_err    <= 1'b0;    // loi
                        end
                    end else begin
                        sample      <= sample + 4'b1;
                    end
                end
                default: begin
                    state       <= start_state;
                    sample      <= 4'd0;
                    index       <= 3'd0;
                end
            endcase
        end
    end
end
endmodule


