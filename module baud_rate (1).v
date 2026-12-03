module baud_rate_generator #(
    parameter CLK_FREQ = 50000000, //XUNG NHIP HE THONG
    parameter BAUD_RATE = 9600      // TOC DO TRUYEN MAC DINH
)(
    input wire clk,
    input wire rst_n,
    output reg rx_tick, // xung lay mau 16x rx
    output reg rx_tick  // xung truyen 1x tx
)
localparam integer RX_DIV = CLK_FREQ / BAUD_RATE;

















endmodule