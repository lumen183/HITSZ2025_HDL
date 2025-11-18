module counter #(
    parameter DIV = 24'd199999
)(
    input  wire clk,        
    input  wire rst,
    input  wire en,
    output reg half_done,                
    output reg outer
);

reg [23:0] cnt_single; 


always @(posedge clk or posedge rst) begin
    if (rst) begin
        cnt_single <= 24'd0;
    end else begin
        if (en) begin
            if (cnt_single == DIV) begin
                cnt_single <= 24'd0;
            end else begin
                cnt_single <= cnt_single + 1'b1;
            end
        end
        else begin 
            cnt_single <= 24'd0;
        end
    end
end

always @(posedge clk or posedge rst) begin
    if (rst) begin
        outer <= 1'b0;  // 复位时输出0
        half_done <= 1'b0;
    end else begin
        if (en) begin
            outer <= (cnt_single == DIV) ? 1'b1 : 1'b0;
            half_done <= (cnt_single == DIV/2) ? 1'b1 : 1'b0;
        end else begin
            outer <= 1'b0;
            half_done <= 1'b0;
        end
    end
end

endmodule