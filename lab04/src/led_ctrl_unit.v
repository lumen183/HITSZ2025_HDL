module led_ctrl_unit#(
    parameter DIV_2MS = 24'd24999 
)(
    input wire rst,              
    input wire clk,              
    input wire [31:0] display,  
    output reg [7:0] led_en,      
    output reg [7:0] led_cx       
);

reg [3:0] now_idx = 4'b0000;
reg [3:0] MAX_IDX = 4'b0111;
wire idx_plus;
reg [3:0] cur_data;


counter #(
    .DIV_2MS(DIV_2MS) 
) u_counter (
    .clk      (clk),   
    .rst    (rst),   
    .cnt_inc  (idx_plus)   
);

// 更新idx
always @(posedge clk or posedge rst) begin
    if (rst) begin
        now_idx <= 4'b0000;
        led_en  <= 8'h00;       // 复位时全灭
        cur_data <= 4'h0;
    end else begin
        if (idx_plus) begin
            if (now_idx == MAX_IDX) now_idx <= 4'b0000;
            else now_idx <= now_idx + 1'b1;
        end
        led_en <= ~(8'b1000_0000 >> now_idx);
        cur_data <= display[(7 - now_idx) * 4 +: 4];
    end
end

always @(posedge clk) begin
    case(cur_data)
        4'h0: led_cx = 8'h03;  // 0: CA=0, CB=0, CC=0, CD=0, CE=0, CF=0, CG=1, DP=1
        4'h1: led_cx = 8'h9F;  // 1: CA=1, CB=0, CC=0, CD=1, CE=1, CF=1, CG=1, DP=1
        4'h2: led_cx = 8'h25;  // 2: CA=0, CB=0, CC=1, CD=0, CE=0, CF=1, CG=0, DP=1
        4'h3: led_cx = 8'h0D;  // 3: CA=0, CB=0, CC=0, CD=0, CE=1, CF=1, CG=0, DP=1
        4'h4: led_cx = 8'h99;  // 4: CA=1, CB=0, CC=0, CD=1, CE=1, CF=0, CG=0, DP=1
        4'h5: led_cx = 8'h49;  // 5: CA=0, CB=1, CC=0, CD=0, CE=1, CF=0, CG=0, DP=1
        4'h6: led_cx = 8'h41;  // 6: CA=0, CB=1, CC=0, CD=0, CE=0, CF=0, CG=0, DP=1
        4'h7: led_cx = 8'h1F;  // 7: CA=0, CB=0, CC=0, CD=1, CE=1, CF=1, CG=1, DP=1
        4'h8: led_cx = 8'h01;  // 8: CA=0, CB=0, CC=0, CD=0, CE=0, CF=0, CG=0, DP=1
        4'h9: led_cx = 8'h09;  // 9: CA=0, CB=0, CC=0, CD=0, CE=1, CF=0, CG=0, DP=1
        default: led_cx = 8'hFF;  // 默认全灭（所有段为1，无点亮）
    endcase
end
endmodule