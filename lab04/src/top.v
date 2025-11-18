module top #(
    parameter DIV_MAX = 25'd10_000_000, // 计时器
    parameter THROTTLE_RATE = 25'd1999999,// A32消抖计时参数
    parameter DIV_2MS = 25'd199999 // 轮询
    
)(
    input wire clk,
    input wire rst, 
    input wire button, 
    input wire cnt, 
    input wire en, 
    output wire [7:0] led_en,      // 位选信号 从7到0
    output wire [7:0] led_cx       // 段选信号
);

wire [7:0] A76_out;
wire [7:0] A54_out;
wire [7:0] A32_out;
wire [7:0] A10_out;

A76 u_A76 (
    .digits(A76_out)
);

A54 u_A54 (
    .clk(clk),
    .rst(rst),
    .button(cnt),
    .digits(A54_out)
);


A32 #(
    .THROTTLE_RATE(THROTTLE_RATE) 
) u_A32 (
    .clk(clk),
    .rst(rst),
    .button(cnt),
    .digits(A32_out)
);

A10 #(
    .DIV_MAX(DIV_MAX) 
) u_A10 (
    .clk(clk),
    .rst(rst),
    .button(button),
    .digits(A10_out)
);



led_ctrl_unit #(
    .DIV_2MS(DIV_2MS) 
) u_led_ctrl_unit (
    .rst(rst),
    .clk(clk),
    .display(en ? {A76_out, A54_out, A32_out, A10_out} : 32'b11111111111111111111111111111111), // 全灭
    .led_en(led_en),
    .led_cx(led_cx)
);





endmodule