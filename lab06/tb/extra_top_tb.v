`timescale 1ns/1ps
module top_tb;

    reg clk;
    reg rst;
    reg din;
    wire dout;

    top u_top (
        .clk(clk),
        .rst(rst),
        .din(din),
        .dout(dout)
    );

    initial begin
        clk = 0;
        forever #1 clk = ~clk;
    end

    localparam integer BIT_TICKS = 10416;
    task send_char(input [7:0] ch);
        integer i;
        begin
            din = 1'b0; // start
            repeat (BIT_TICKS) @(posedge clk);
            // 8个
            for (i = 0; i < 8; i = i + 1) begin
                din = (ch >> i) & 1'b1;
                repeat (BIT_TICKS) @(posedge clk);
            end
            din = 1'b1;
            repeat (BIT_TICKS) @(posedge clk);
        end
    endtask

    task send_string(input reg [8*32-1:0] s, input integer len);
        integer idx;
        begin
            for (idx = 0; idx < len; idx = idx + 1) begin
                send_char(s[8*idx +:8]);
                // 5 cycle gap
                repeat (5) @(posedge clk);
            end
        end
    endtask

    initial begin
        //$dumpfile("top_tb.vcd");
        //$dumpvars(0, top_tb);
        din = 1'b1; 
        rst = 1'b1; 
        repeat (10) @(posedge clk);
        rst = 1'b0;

        repeat (5) @(posedge clk);

    // 发送1hitsz1查看能否正常匹配
    send_char("1");
    repeat (5*BIT_TICKS) @(posedge clk);
    send_char("h");
    repeat (5*BIT_TICKS) @(posedge clk);
    send_char("i");
    repeat (5*BIT_TICKS) @(posedge clk);
    send_char("t");
    repeat (5*BIT_TICKS) @(posedge clk);
    send_char("s");
    repeat (5*BIT_TICKS) @(posedge clk);
    send_char("z");
    repeat (5*BIT_TICKS) @(posedge clk);
    send_char("1");
    repeat (5*BIT_TICKS) @(posedge clk);
    send_char(8'h3B); // ';'

    repeat (30*BIT_TICKS) @(posedge clk);
        $display("SIM FINISHED");
        $finish;
    end
    reg dout_prev;
    initial dout_prev = 1'b1;

    integer bit_i;
    integer half_ticks;
    reg [7:0] rx_byte;
    initial begin
        rx_byte = 8'd0;
    end

    always @(posedge clk) begin
        dout_prev <= dout;
        if (dout_prev == 1'b1 && dout == 1'b0) begin
            half_ticks = BIT_TICKS/2;
            repeat (half_ticks) @(posedge clk);
            repeat (BIT_TICKS) @(posedge clk);
            rx_byte = 8'b0;
            for (bit_i = 0; bit_i < 8; bit_i = bit_i + 1) begin
                rx_byte[bit_i] = dout;
                repeat (BIT_TICKS) @(posedge clk);
            end
            // now at stop-bit center
            if (dout !== 1'b1) begin
                $display("%0t: WARNING stop bit != 1 (stop=%b)", $time, dout);
            end
            $display("%0t: dout frame received -> %0d (0x%02X) char='%c'", $time, rx_byte, rx_byte, rx_byte);
            if (rx_byte == 8'd3) begin
                $display("%0t: Found frame equal to 3 -> PASS", $time);
            end
        end
    end

endmodule
