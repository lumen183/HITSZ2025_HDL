module recv_drivier#(
    parameter DIV_2MS = 24'd24999
)(
    input wire clk,
    input wire rst,
    input wire din,
    output wire [7:0] led_en,      // 位选信号 从7到0
    output wire [7:0] led_cx       // 段选信号
);

// 记录两部分输出
wire [7:0] data_recv;
wire data_valid;
uart_recv u_uart_recv (
    .clk(clk),
    .rst(rst),
    .din(din),
    .valid(data_valid),
    .data(data_recv)
);

// 左侧两个数字显示接受数据数量
reg [6:0] recv_nums;
reg [7:0] tenth_of_nums;
reg [7:0] unit_of_nums;
always @(posedge clk or posedge rst) begin
    if (rst) begin
        recv_nums <= 0;
    end else if (data_valid) begin
        if (data_recv == 8'd59) begin
            recv_nums <= 0;  // 收到;时清空显示
        end else begin
            recv_nums <= recv_nums + 1;
        end
    end
    else if (recv_nums == 100) begin
        recv_nums <= 0;
    end
end

always @(posedge clk or posedge rst) begin
    if (rst) begin
        tenth_of_nums <= 0;
        unit_of_nums <= 0;
    end else begin
        tenth_of_nums <= recv_nums / 10 + 6'd48 ; // 取十位并转化为ASCII码
        unit_of_nums <= recv_nums % 10 + 6'd48; // 取个位并转化为ASCII码
    end
end

reg [47:0] recent_chars;

// 特判终结符
always @(posedge clk or posedge rst) begin
    if (rst) begin
        recent_chars <= 48'd0;
    end else if (data_valid) begin
        if (data_recv == 8'd59) begin // 收到;时清空显示
            recent_chars <= 48'd0;
        end else begin
            recent_chars <= {recent_chars[39:0], data_recv}; // 左移并追加最新字符
        end
    end
end

reg [63:0]display_chars;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        display_chars <= 64'd0;
    end else begin
        display_chars <= {tenth_of_nums, unit_of_nums, recent_chars}; // 显示最近收到的6个字符
    end
end

led_ctrl_unit #(
    .DIV_2MS(DIV_2MS) 
) u_led_ctrl_unit (
    .rst(rst),
    .clk(clk),
    .display(display_chars),
    .led_en(led_en),
    .led_cx(led_cx)
);

endmodule
