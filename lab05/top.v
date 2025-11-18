`timescale 1ns / 1ps

module top(
    input wire clk,
    input wire rst,
    output wire dout
);

parameter BAUD_CYCLES    = 32'd10416;    // 波特率对应时钟（9600bps@100MHz）
parameter BITS_PER_FRAME = 10;           // 一帧数据：1起始位+8数据位+1停止位
parameter FRAME_CYCLES   = BAUD_CYCLES * BITS_PER_FRAME;  // 单字符发送总周期
parameter INTER_TIME     = 32'd20000000; // 间隔时间（0.2s@100MHz）
parameter STR_LEN        = 15;           

// 定义hitsz2024311525
wire [7:0] my_string [0:STR_LEN-1];
assign my_string[0]  = "h";
assign my_string[1]  = "i";
assign my_string[2]  = "t";
assign my_string[3]  = "s";
assign my_string[4]  = "z";
assign my_string[5]  = "2";
assign my_string[6]  = "0";
assign my_string[7]  = "2";
assign my_string[8]  = "4";
assign my_string[9]  = "1";
assign my_string[10] = "1";
assign my_string[11] = "1";
assign my_string[12] = "1";
assign my_string[13] = "1";
assign my_string[14] = "1";



localparam SENDING  = 1'b1; 
localparam INTERVAL = 1'b0;  


reg current_state, next_state;

reg [3:0]  idx;         
reg [31:0] char_cnt;    
reg [31:0] gap_cnt;   
reg [7:0]  outnum;      
reg        uart_valid; 

always @(posedge clk or posedge rst) begin
    if (rst) begin
        current_state <= SENDING; 
    end else begin
        current_state <= next_state; 
    end
end


always @(*) begin 
    case (current_state)
        SENDING: begin
            // 单字符发送完成（计数器达到一帧）
            if (char_cnt >= FRAME_CYCLES - 1) begin
                if (idx == STR_LEN - 1) begin
                    next_state = INTERVAL;  
                end else begin
                    next_state = SENDING;  
                end
            end else begin
                next_state = SENDING; 
            end
        end
        
        INTERVAL: begin
            if (gap_cnt >= INTER_TIME - 1) begin
                next_state = SENDING;  
            end else begin
                next_state = INTERVAL; 
            end
        end
    endcase
end


always @(posedge clk or posedge rst) begin
    if (rst) begin
        idx         <= 4'd0;
        outnum      <= my_string[0];
        uart_valid  <= 1'b1;
        char_cnt    <= 32'd0;
        gap_cnt     <= 32'd0;
    end else begin
        case (current_state)
            SENDING: begin
                if (uart_valid) begin
                    // valid有效一周期
                    uart_valid <= 1'b0;
                    char_cnt    <= 32'd0;
                end else begin
                    if (char_cnt >= FRAME_CYCLES - 1) begin
                        if (idx == STR_LEN - 1) begin
                            gap_cnt <= 32'd0; 
                        end else begin
                            idx         <= idx + 1;
                            outnum      <= my_string[idx + 1];  
                            uart_valid  <= 1'b1;           
                            char_cnt    <= 32'd0;           
                        end
                    end else begin
                        char_cnt <= char_cnt + 1;  
                    end
                end
            end
            
            INTERVAL: begin
                if (gap_cnt >= INTER_TIME - 1) begin
                    idx         <= 4'd0;
                    outnum      <= my_string[0];
                    uart_valid  <= 1'b1;
                    char_cnt    <= 32'd0;
                end else begin
                    gap_cnt <= gap_cnt + 1; 
                end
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