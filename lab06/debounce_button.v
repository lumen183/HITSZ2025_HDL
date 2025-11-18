module debounce_button #(
    parameter THROTTLE_RATE = 1000000 // 10^8 Hz
)(
    input wire clk,
    input wire rst,
    input wire button,
    output wire button_valid
);


    reg button_reg0, button_reg1;
    wire button_posedge;


always @(posedge clk or posedge rst) begin
    if (rst)
        button_reg0 <= 1'b0; 
    else
        button_reg0 <= button;
end

always @(posedge clk or posedge rst) begin
    if (rst)
        button_reg1 <= 1'b0; 
    else
        button_reg1 <= button_reg0;
end

assign button_posedge = ~button_reg1 & button_reg0;
reg pos_edge_flag;


always @(posedge clk or posedge rst) begin
    if (rst) begin
        pos_edge_flag <= 1'b0;
    end else begin 
        if (button_posedge && !pos_edge_flag) begin 
            pos_edge_flag <= 1'b1;
        end
        else if (pos_edge_flag) begin
            if (~button_reg1)  begin 
                pos_edge_flag <= 1'b0;
            end 
        end
    end
end

// 通过计数器实现
reg [31:0] time_cnt;
always @(posedge clk or posedge rst) begin
    if (rst) begin
        time_cnt <= 32'd0;
    end else begin 
        if (pos_edge_flag) begin
            if (time_cnt >= THROTTLE_RATE) begin  
                time_cnt <= 32'd0;
            end else begin
                time_cnt <= time_cnt + 1;
            end
        end else begin
            time_cnt <= 32'd0;
        end
    end
end

endmodule