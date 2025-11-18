module A54(
    input wire clk,
    input wire rst,
    input wire button,  
    output reg [7:0] digits 
);

reg [6:0] inner_digits; // 内部计数器（0-99
reg [3:0] ten_digit;   
reg [3:0] unit_digit;   

reg button_reg;
wire button_posedge;

always @(posedge clk or posedge rst) begin
    if (rst)
        button_reg <= 1'b0; 
    else
        button_reg <= button;
end


assign button_posedge = button & ~button_reg;


always @(posedge clk or posedge rst) begin
    if (rst)
        inner_digits <= 7'd0; 
    else if (button_posedge)  
        inner_digits <= inner_digits + 1'b1;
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