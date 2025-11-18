module A10#(
    parameter DIV_MAX = 25'd10_000_000
)(
    input wire clk,
    input wire rst,
    input wire button,  // 计数器启停
    output reg [7:0] digits // 显示的数字
);

// 二级级联寄存器
reg sig_reg0, sig_reg1;
wire pos_edge;
reg sig_result = 1'b1;

always @(posedge clk or posedge rst) begin
    if (rst) sig_reg0 <= 1'b0;
    else sig_reg0 <= button;
end

always @(posedge clk or posedge rst) begin
    if (rst) sig_reg1 <= 1'b0;
    else sig_reg1 <= sig_reg0;
end

assign pos_edge = sig_reg1 & ~sig_reg0;

always @(posedge clk or posedge rst) begin
    if (rst) sig_result <= 1'b1;
    else if (pos_edge) sig_result <= ~sig_result;
end



// 计数器
reg [24:0] div_cnt; 
reg cnt_inc;

always @(posedge clk or posedge rst) begin
    if (rst) div_cnt <= 25'b0;
    else if (sig_result == 1'b1) begin
        if (div_cnt == DIV_MAX) div_cnt <= 25'b0;
        else div_cnt <= div_cnt + 1'b1;
    end else begin
        div_cnt <= 25'b0;
    end
end

always @(posedge clk or posedge rst) begin
    if (rst) cnt_inc <= 1'b0;
    else if (div_cnt == DIV_MAX && sig_result == 1'b1) cnt_inc <= 1'b1;
    else cnt_inc <= 1'b0;
end

//31时归零
reg [5:0] inner_digits;

always @(posedge clk or posedge rst) begin
    if (rst) 
        inner_digits <= 5'd0; 
    else if (cnt_inc) begin 
        if (inner_digits == 5'd31) 
            inner_digits <= 5'd0;
        else 
            inner_digits <= inner_digits + 1'b1;
    end
end

// 分隔十位和个位
reg [3:0]tenth_digit;
reg [3:0] unit_digit;
always @(posedge clk or posedge rst) begin
    if (rst) begin
        tenth_digit <= 4'b0;
        unit_digit <= 4'b0;
        digits <= 8'b0;
    end else begin
        tenth_digit <= inner_digits / 10;
        unit_digit <= inner_digits % 10;
        digits <= {tenth_digit, unit_digit};
    end
end

endmodule
