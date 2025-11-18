`timescale 1ns / 1ps

module uart_recv(
    input                   clk,   
    input                   rst,   
    input                   din,   // 串口数据输入
    output reg              valid, // 为1表明输出的数据data有效，只维持一个时钟周期
    output reg [7:0]        data   
);

    localparam    IDLE  = 2'b00;
    localparam    START = 2'b01;
    localparam    DATA  = 2'b10;
    localparam    STOP  = 2'b11;

    reg [1:0] current_state, next_state;
    reg [2:0] data_stage;
    reg [7:0] data_reg;
    wire frame_mid;
    reg active;
    counter #(
        32'd10416
    ) u_counter (
        .clk(clk),
        .rst(rst),
        .en(active),
        .half_done(frame_mid),
        .outer()
    );

    always @(posedge clk or posedge rst) begin
        if (rst)    current_state <= IDLE;
        else        current_state <= next_state;
    end

    always @* begin
        case (current_state)
            IDLE: begin
                if (din == 1'b0) begin
                    next_state = START;
                end else begin
                    next_state = IDLE;
                end
            end
            START: begin
                if (frame_mid) next_state = DATA;
                else next_state = START;
            end

            DATA: begin
                //  中间的数据位仍然是1帧
                if (frame_mid) begin
                    if (data_stage == 3'd7) next_state = STOP;
                    else next_state = DATA;
                end else begin
                    next_state = DATA;
                end

            end

            STOP: begin
                if (frame_mid) next_state = IDLE;
                else next_state = STOP;
            end

            default: next_state = IDLE;
        endcase
    end

// 每个状态如何读数据
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            data_stage <= 3'b000;
            data_reg <= 8'd0;
            active <= 1'b0;
            data <= 8'd0;
            valid <= 1'b0;
        end else begin

            if (valid) valid <= 1'b0;

            if (next_state == START && current_state == IDLE) begin
                active <= 1'b1; // 开始计时
            end
            else if (next_state == IDLE && current_state == STOP) begin 
                active <= 1'b0; // 停止计时
                valid <= 1'b1;
                data <= data_reg;
            end

            case (current_state)
                IDLE: begin
                    data_stage <= 3'b000;
                    data_reg <= 8'd0;
                end
                START: begin
                    data_stage <= 3'b000;
                    data_reg <= 8'd0;
                end
                DATA: begin
                    if (frame_mid) begin
                        data_reg[data_stage] <= din;
                        data_stage <= data_stage + 1;
                    end
                end
                STOP: begin
                    if (frame_mid) begin
                        data <= data_reg;
                    end
                end
                default: begin //同IDLE
                    data_stage <= 3'b000;
                    data_reg <= 8'd0;
                end
            endcase
        end
    end




endmodule