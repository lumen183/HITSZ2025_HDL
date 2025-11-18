module A32#(
    parameter THROTTLE_RATE = 25'd1999999
)(
    input wire clk,
    input wire rst,
    input wire button,  
    output reg [7:0] digits 
);

reg [6:0] inner_digits; // 内部计数器（0-99
reg [3:0] ten_digit;   
reg [3:0] unit_digit;   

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

//消抖

reg [24:0] time_diff;
reg pos_edge_flag;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        time_diff <= 25'd0;
        pos_edge_flag <= 1'b0;
        inner_digits <= 7'd0; 
    end else begin 
        
        if (button_posedge && !pos_edge_flag) begin 
            pos_edge_flag <= 1'b1;
            time_diff <= 25'd0;
        end
        else if (pos_edge_flag) begin 
            if (~button_reg1)  begin 
                pos_edge_flag <= 1'b0;
                time_diff <= 25'd0;
            end else begin
                if (time_diff >= THROTTLE_RATE) begin  
                    inner_digits <= inner_digits + 1'b1;
                    pos_edge_flag <= 1'b0;
                    time_diff <= 25'd0;
                end else begin 
                    time_diff <= time_diff + 1;
                end
            end
        end
    end
end


always @(posedge clk or posedge rst) begin
    if (rst) begin
        ten_digit <= 4'd0;
        unit_digit <= 4'd0;
        digits <= 8'd0;
    end else begin
        ten_digit <= inner_digits / 10;  
        unit_digit <= inner_digits % 10; 
        digits <= {ten_digit, unit_digit}; 
    end

end

endmodule