module top(
    input wire clk,
    input wire rst,
    input wire din,
    output wire dout
);

wire recv_valid;
wire [7:0] recv_data;

uart_recv u_uart_recv(
    .clk(clk),
    .rst(rst),
    .din(din),
    .valid(recv_valid),
    .data(recv_data)
);

send_driver u_send_driver(
    .clk(clk),
    .rst(rst),
    .valid(recv_valid),
    .data_recv(recv_data),
    .dout(dout)
);



endmodule