module send_driver(
    input wire clk,        
    input wire rst,
    input wire valid,        
    input wire [7:0] data_recv,   // 接收从recv模块收到的字符
    output wire dout         // connect to usb_uart tx pin
);

reg [39:0] data_buffer; // 5个字符的缓冲区
reg recv_done;

 
always @(posedge clk or posedge rst) begin
    if (rst) begin
        data_buffer <= 40'd0;
        recv_done <= 0;
    end else if (recv_done) begin 
            recv_done <= 0;
            data_buffer <= 0;
    end else if (valid) begin
        if (data_recv == 8'd59) begin
            recv_done <= 1;
        end else begin
            data_buffer <= {data_buffer[31:0], data_recv};
            recv_done <= 0;
        end
    end else begin
        recv_done <= 0;
    end
end


reg [1:0]out_num; 
reg send_valid;          // 发送脉冲，确保数据先锁存再启动串口

always @(posedge clk or posedge rst) begin
    if (rst) begin
        out_num <= 2'd0;
    end else if (send_valid) begin
        out_num <= 2'd0;   // 发送后重置
    end else begin
        if (out_num == 2'd0) begin
        casez (data_buffer)
            40'h7374617274: out_num <= 2'd1; // start（5字符完全匹配）
            40'h73746F70zz: out_num <= 2'd2; // stop（前4字符匹配，第5任意）
            40'hzz73746F70: out_num <= 2'd2; // stop
            40'h686974737A: out_num <= 2'd3; // hitsz（5字符完全匹配）
            default: out_num <= 2'd0;
        endcase
        end
    end
end

reg [7:0] out_data;
always @(posedge clk or posedge rst) begin
    if (rst) begin
        out_data <= 8'd48; 
    end else if (recv_done) begin 
        case (out_num)
            2'd1: out_data <= 8'd49; 
            2'd2: out_data <= 8'd50;
            2'd3: out_data <= 8'd51;
            default: out_data <= 8'd48;
        endcase
    end
end

// recv_done延后一拍，对齐上面的操作
always @(posedge clk or posedge rst) begin
    if (rst) begin
        send_valid <= 1'b0;
    end else begin
        send_valid <= recv_done;
    end
end

uart_send u_uart_send(
    .clk(clk),
    .rst(rst),
    .valid(send_valid), // 单周期触发发送
    .data(out_data),
    .dout(dout)
);

endmodule
