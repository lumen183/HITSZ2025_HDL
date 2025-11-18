module counter #(
    parameter DIV_1MS = 24'd99_999,      // 1ms：100,000个周期（100,000-1）
    parameter DIV_10MS = 24'd999_999,    // 10ms
    parameter DIV_50MS = 25'd4_999_999,  // 50ms
    parameter DIV_200MS = 25'd19_999_999 // 200ms
)(
    input  wire clk,  
    input  wire rst,    
    input  wire button,
    input  wire [1:0] freq_set,
    input  wire dir_set,  // 0向右，1向左
    output reg  [7:0] led
);

reg sig_r0, sig_r1, sig_r2, sig_result;

wire [24:0] div_max = (freq_set == 2'b11) ? DIV_1MS   :
                    (freq_set == 2'b10) ? DIV_10MS  :
                    (freq_set == 2'b01) ? DIV_50MS  :
                                            DIV_200MS;

reg [24:0] div_cnt;
reg cnt_inc;


// 级联寄存器部分
always @(posedge clk or posedge rst) begin 
    if (rst) sig_r0 <= 1'b0;
    else sig_r0 <= button;
end

always @(posedge clk or posedge rst) begin 
    if (rst) sig_r1 <= 1'b0;
    else sig_r1 <= sig_r0;
end

always @(posedge clk or posedge rst) begin 
    if (rst) sig_r2 <= 1'b0;
    else sig_r2 <= sig_r1;
end

assign pos_edge =  ~sig_r2 & sig_r1;

// 获取按键信号要开始还是停止
always @(posedge clk or posedge rst) begin
    if (rst) sig_result <= 1'b0;
    else if (pos_edge) begin
        sig_result <= ~sig_result;
    end
end

always @(posedge clk or posedge rst) begin
    if (rst) div_cnt <= 24'b0;
    else if (sig_result == 1'b1) begin
        if (div_cnt == div_max) div_cnt <= 24'b0;
        else div_cnt <= div_cnt + 1'b1;
    end else begin
        div_cnt <= 24'b0;
    end
end

always @(posedge clk or posedge rst) begin
    if (rst) cnt_inc <= 1'b0;
    else if (div_cnt == div_max && sig_result == 1'b1) cnt_inc <= 1'b1;
    else cnt_inc <= 1'b0;
end


always @(posedge clk or posedge rst) begin
    if (rst) led <= 8'b0000_0001;
    else if (cnt_inc) begin
        if (dir_set == 1'b0) begin // 向右移
            led <= {led[0], led[7:1]};
        end else begin // 向左移
            led <= {led[6:0], led[7]};
        end
    end
end

endmodule