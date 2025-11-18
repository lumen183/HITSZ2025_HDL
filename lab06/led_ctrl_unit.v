module led_ctrl_unit#(
    parameter DIV_2MS = 24'd24999 
)(
    input wire rst,              
    input wire clk,              
    input wire [63:0] display,  
    output reg [7:0] led_en,      
    output reg [7:0] led_cx       
);

reg [3:0] now_idx = 4'b0000;
reg [3:0] MAX_IDX = 4'b0111;
wire idx_plus;
reg [7:0] cur_data;


counter #(
    .DIV(DIV_2MS)
) u_counter (
    .clk(clk),
    .rst(rst),
    .en(1'b1),
    .half_done(),
    .outer(idx_plus)
);
always @(posedge clk or posedge rst) begin
    if (rst) begin
        now_idx <= 4'b0000;
        led_en  <= 8'h00;       // 复位时全灭
        cur_data <= 8'h00;
    end else begin
        if (idx_plus) begin
            if (now_idx == MAX_IDX) now_idx <= 4'b0000;
            else now_idx <= now_idx + 1'b1;
        end
        led_en <= ~(8'b1000_0000 >> now_idx);
        cur_data <= display[(7 - now_idx) * 8 +: 8];
    end
end

always @(posedge clk) begin
    case(cur_data)
        // 数字 0~9（ASCII 码 0x30~0x39）
        8'h30: led_cx = 8'h03;  // '0'：CA=0, CB=0, CC=0, CD=0, CE=0, CF=0, CG=1, DP=1
        8'h31: led_cx = 8'h9F;  // '1'：CA=1, CB=0, CC=0, CD=1, CE=1, CF=1, CG=1, DP=1
        8'h32: led_cx = 8'h25;  // '2'：CA=0, CB=0, CC=1, CD=0, CE=0, CF=1, CG=0, DP=1
        8'h33: led_cx = 8'h0D;  // '3'：CA=0, CB=0, CC=0, CD=0, CE=1, CF=1, CG=0, DP=1
        8'h34: led_cx = 8'h99;  // '4'：CA=1, CB=0, CC=0, CD=1, CE=1, CF=0, CG=0, DP=1
        8'h35: led_cx = 8'h49;  // '5'：CA=0, CB=1, CC=0, CD=0, CE=1, CF=0, CG=0, DP=1
        8'h36: led_cx = 8'h41;  // '6'：CA=0, CB=1, CC=0, CD=0, CE=0, CF=0, CG=0, DP=1
        8'h37: led_cx = 8'h1F;  // '7'：CA=0, CB=0, CC=0, CD=1, CE=1, CF=1, CG=1, DP=1
        8'h38: led_cx = 8'h01;  // '8'：CA=0, CB=0, CC=0, CD=0, CE=0, CF=0, CG=0, DP=1
        8'h39: led_cx = 8'h09;  // '9'：CA=0, CB=0, CC=0, CD=0, CE=1, CF=0, CG=0, DP=1
        8'h41, 8'h61: led_cx = 8'h11;  // A/a：CA=0, CB=0, CC=0, CD=1, CE=0, CF=0, CG=0, DP=1
        8'h42, 8'h62: led_cx = 8'hC1;  // B/b：CA=1, CB=1, CC=0, CD=0, CE=0, CF=0, CG=0, DP=1 C
        8'h43, 8'h63: led_cx = 8'h63;  // C/c：CA=0, CB=1, CC=1, CD=0, CE=0, CF=0, CG=1, DP=1
        8'h44, 8'h64: led_cx = 8'h85;  // D/d：CA=1, CB=0, CC=0, CD=0, CE=0, CF=1, CG=0, DP=1
        8'h45, 8'h65: led_cx = 8'h61;  // E/e：CA=0, CB=1, CC=1, CD=0, CE=0, CF=0, CG=0, DP=1
        8'h46, 8'h66: led_cx = 8'h71;  // F/f：CA=0, CB=1, CC=1, CD=1, CE=0, CF=0, CG=0, DP=1
        default: led_cx = 8'hFF;
    endcase
end
endmodule