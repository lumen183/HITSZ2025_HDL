module counter #(
    parameter DIV_2MS = 24'd199999
)(
    input  wire clk,        
    input  wire rst,                
    output reg cnt_inc
);

reg [23:0] cnt_single; 


always @(posedge clk or posedge rst) begin
    if (rst) begin
        cnt_single <= 24'd0;
    end else begin
        if (cnt_single == DIV_2MS) begin
            cnt_single <= 24'd0;
        end else begin
            cnt_single <= cnt_single + 24'd1;
        end
    end
end

always @(posedge clk or posedge rst) begin
    if (rst) begin
        cnt_inc <= 1'b0;  // 复位时输出0
    end else begin
        cnt_inc <= (cnt_single == DIV_2MS) ? 1'b1 : 1'b0;
    end
end


endmodule