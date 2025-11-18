module top(
    input wire clk,
    input wire rst,
    input wire sending_button,  // 输入后开始发送数据
    input wire din,
    output wire dout,
    output wire [7:0] led_en ,
    output wire [7:0] led_cx 
);


send_driver u_send_driver(
    .clk(clk),
    .rst(rst),
    .button(sending_button),
    .dout(dout)
);

recv_drivier u_recv_drivier(
    .clk(clk),
    .rst(rst),
    .din(din),
    .led_en(led_en),      // 位选信号 从7到0
    .led_cx(led_cx)       // 段选信号
);

endmodule