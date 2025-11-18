module send_driver(
    input wire clk,        
    input wire rst,        
    input wire button, 
    output wire dout         // connect to usb_uart tx pin
);
    parameter BAUD_CYCLES = 32'd10416;   //波特率
    parameter BITS_PER_FRAME = 10;       //一帧10个bit，
    parameter FRAME_CYCLES = BAUD_CYCLES * BITS_PER_FRAME;  
    parameter STR_LEN = 10;

    reg [7:0] outnum;
    wire button_valid;
    reg uart_valid; // 表示下一个FRAME的bit对uart_send有效，仅亮起一个周期

    reg sending_start; // 表示开始发送数据


    //对数组赋值貌似只能这样操作
    wire [7:0] my_string [0:STR_LEN-1];


    assign my_string[0] = 8'h32;  
    assign my_string[1] = 8'h30;  
    assign my_string[2] = 8'h32;  
    assign my_string[3] = 8'h34;  
    assign my_string[4] = 8'h31;  
    assign my_string[5] = 8'h31;  
    assign my_string[6] = 8'h31;  
    assign my_string[7] = 8'h31;  
    assign my_string[8] = 8'h31;  
    assign my_string[9] = 8'h31;  


    reg [3:0] idx; // 0--9个数
    reg [31:0] time_cnt; // 计时器
    reg [3:0] delay_cnt; // 延时计数器


    debounce_button u_debounce_button(
       .clk(clk),
       .rst(rst),
       .button(button),
       .button_valid(button_valid) // button_valid为发送一轮数据(2024311525)的信号，与uart_valid不同，后者为发送一个data的信号
    );

    reg [1:0] current_state, next_state;
    parameter S_IDLE = 0, S_SEND = 1, S_DELAY = 2;

    always@(posedge clk or negedge rst) begin
        if(rst) current_state <= S_IDLE;
        else current_state <= next_state;
    end

    always @(*) begin
            case(current_state)
                S_IDLE: begin
                    if(button_valid) next_state <= S_SEND;
                    else next_state <= S_IDLE;
                end
                S_SEND: begin
                    if(time_cnt == FRAME_CYCLES - 1) begin
                        if (idx < STR_LEN - 1) begin
                            next_state <= S_DELAY;
                        end else begin
                            next_state <= S_IDLE;
                        end
                    end else begin
                        next_state <= S_SEND;
                    end
                end
                S_DELAY: begin
                    if (delay_cnt == 10420) begin
                        next_state <= S_SEND;
                    end else begin
                        next_state <= S_DELAY;
                    end
                end
                default: next_state <= S_IDLE;
            endcase
        end


    always @(posedge clk or negedge rst) begin
        if(rst) begin
            idx <= 4'd0;
            time_cnt <= 32'd0;
            uart_valid <= 1'b0;
            outnum <= 8'd0;
            delay_cnt <= 4'd0;
        end else begin
            case(current_state)
                S_IDLE: begin
                    time_cnt <= 32'd0;
                    uart_valid <= 1'b0;
                    outnum <= 8'd0;
                    delay_cnt <= 4'd0;
                    if (button_valid) begin // 接收到0变为send
                        uart_valid <= 1'b1;
                        outnum <= my_string[0];
                        idx <= 4'd0;
                    end else begin
                        idx <= 4'd0;
                    end
                end
                S_SEND: begin
                    uart_valid <= 1'b0;
                    if(time_cnt < FRAME_CYCLES - 1) begin
                        time_cnt <= time_cnt + 1'b1;
                    end else begin
                        time_cnt <= 32'd0;
                    end
                end
                S_DELAY: begin
                    if (delay_cnt < 10420) begin
                        delay_cnt <= delay_cnt + 1;
                    end else begin
                        delay_cnt <= 0;
                        // 加个延时
                        if (idx < STR_LEN - 1) begin
                            idx <= idx + 1;
                            uart_valid <= 1'b1;
                            outnum <= my_string[idx + 1];
                        end
                    end
                end
                default: begin
                    idx <= 4'd0;
                    time_cnt <= 32'd0;
                    uart_valid <= 1'b0;
                    outnum <= 8'd0;
                    delay_cnt <= 4'd0;
                end
            endcase
        end
    end

    uart_send u_uart_send(
        .clk(clk),
        .rst(rst),
        .valid(uart_valid),
        .data(outnum),
        .dout(dout)
    );


endmodule