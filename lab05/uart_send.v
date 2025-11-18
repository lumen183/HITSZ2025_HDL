`timescale 1ns / 1ps

module uart_send(
    input        clk,        
    input        rst,        
    input        valid,       // indicates data is valid （logic high (1)）, last one clock
    input [7:0]  data,        // data to send
    output reg   dout         // connect to usb_uart tx pin
);

localparam IDLE  = 2'b00;   // 空闲态，发送高电平
localparam START = 2'b01;   // 起始态，发送起始位
localparam DATA  = 2'b10;   // 数据态，将8位数据位发送出去
localparam STOP  = 2'b11;   // 停止态，发送停止位

reg [1:0] current_state, next_state;
reg [2:0] data_stage;
reg [7:0] data_reg;
reg active;
wire frame_end;

freq_set #(
    .FREQ(32'd10416)
) u_freq_set (
    .clk(clk),
    .rst(rst),
    .valid(active),
    .outer(frame_end)
);

// 状态变化
always @(posedge clk or posedge rst) begin
    if (rst) begin
        current_state <= IDLE;
    end else begin
        current_state <= next_state;
    end
end

// 转移条件
always @(*) begin
    case (current_state)
        IDLE: begin
            if (valid) begin
                next_state = START;
            end else begin
                next_state = IDLE;
            end
        end
        START: begin
            if (frame_end) begin
                next_state = DATA;
            end else begin
                next_state = START;
            end
        end
        DATA: begin
            if (frame_end) begin
                if (data_stage == 3'd7) begin
                    next_state = STOP;
                end else begin
                    next_state = DATA;
                end
            end else begin
                next_state = DATA;
            end
        end
        STOP: begin
            if (frame_end) begin
                next_state = IDLE;
            end else begin
                next_state = STOP;
            end
        end
        default: begin
            next_state = IDLE;
        end
    endcase
end

always @(posedge clk or posedge rst) begin
    if (rst) begin
        dout <= 1'b1;
        active <= 1'b0;
        data_stage <= 3'd0;
        data_reg <= 8'd0;
    end else begin

        // 先特判一些边界情况
        if (next_state == START && current_state == IDLE) begin 
            active <= 1'b1;
            data_reg <= data;
        end else if (next_state == IDLE && current_state == STOP) begin 
            active <= 1'b0;
        end

        if (current_state == DATA && frame_end) begin
            if (data_stage < 3'd7) begin
                data_stage <= data_stage + 1'b1;
            end
        end else if (next_state == START) begin 
             data_stage <= 3'd0;
        end

        case (current_state)
            IDLE: begin
                dout <= 1'b1;
            end
            START: begin
                dout <= 1'b0;
            end
            DATA: begin
                dout <= data_reg[data_stage];
            end
            STOP: begin
                dout <= 1'b1;
            end
            default: begin
                dout <= 1'b1;
            end
        endcase
    end
end

endmodule