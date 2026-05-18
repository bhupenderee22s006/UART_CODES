`include "baud_rate_generator.v"
`include "uart_sender.v"
`include "uart_rx.v"

module uart_top(

    input clk,
    input rst,
    input wr_en,
    input rdy_clr,
    input [7:0] data_in,

    output rdy,
    output busy,
    output [7:0] data_out
);

// Baud enable signals
wire rx_clk_en;
wire tx_clk_en;

// Serial TX line
wire tx_temp;


// Baud Rate Generator
baud_rate_generator bg(
    .clk(clk),
    .rst(rst),
    .tx_clk_en(tx_clk_en),
    .rx_clk_en(rx_clk_en)
);


// UART Transmitter
uart_sender ut(
    .clk(clk),
    .wr_en(wr_en),
    .clken(tx_clk_en),
    .rst(rst),
    .data_in(data_in),
    .tx(tx_temp),
    .busy(busy)
);


// UART Receiver
uart_receiver ur(
    .clk(clk),
    .rst(rst),
    .rx(tx_temp),
    .rdy_clr(rdy_clr),
    .clken(rx_clk_en),
    .rdy(rdy),
    .data_out(data_out)
);

endmodule