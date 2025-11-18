`timescale 1ns / 1ps

module top_tb;

reg clk;
reg rst;
wire dout;


top u_top (
    .clk(clk),
    .rst(rst),
    .dout(dout)
);

localparam real CLOCK_FREQ = 100*1e6; // 100 MHz
localparam real PERIOD = 1e9/CLOCK_FREQ;
localparam integer BAUD_RATE = 9600;
localparam integer BIT_TICKS = CLOCK_FREQ/BAUD_RATE; // 10416

always #(PERIOD/2) clk = ~clk;

integer bit_index;
reg [9:0] expected_bits;
reg [9:0] rec_bits;
reg [7:0] exp0, exp1, exp2, exp3, exp4, exp5, exp6, exp7, exp8, exp9, exp10, exp11, exp12, exp13, exp14;
reg [7:0] exp_byte;
integer i,j;
integer errors;
reg [7:0] recv_byte;
reg found;
integer scan_count;

initial begin
    exp0  = "h";
    exp1  = "i";
    exp2  = "t";
    exp3  = "s";
    exp4  = "z";
    exp5  = "2";
    exp6  = "0";
    exp7  = "2";
    exp8  = "4";
    exp9  = "1";
    exp10 = "1";
    exp11 = "1";
    exp12 = "1";
    exp13 = "1";
    exp14 = "1";

    clk = 0;
    rst = 1;
    errors = 0;
    bit_index = 0;
    i = 0;
    found = 1'b0;
    scan_count = 0;





    #(100*PERIOD);
    rst = 0;
    #(100*PERIOD);



    while (!found && scan_count < 50) begin

        @(negedge dout);
        #( (BIT_TICKS) * PERIOD / 2.0 );
        rec_bits[0] = dout;
        for (j = 1; j < 10; j = j + 1) begin
            #( (BIT_TICKS) * PERIOD );
            rec_bits[j] = dout;
        end
        recv_byte = {rec_bits[8], rec_bits[7], rec_bits[6], rec_bits[5], rec_bits[4], rec_bits[3], rec_bits[2], rec_bits[1]};

        if (recv_byte == exp0) begin
            $display("开始检测 %0t", $time);

            if (recv_byte !== exp0) errors = errors + 1;
            $display("Char 0: 0x%0h ('%c')", recv_byte, recv_byte);
            //后续字符
            for (i = 1; i < 15; i = i + 1) begin
                @(negedge dout); // 这边貌似需要同步一下，否则会出现错误

                #( (BIT_TICKS) * PERIOD / 2.0 );
                rec_bits[0] = dout;
                for (j = 1; j < 10; j = j + 1) begin
                    #( (BIT_TICKS) * PERIOD );
                    rec_bits[j] = dout;
                end
                recv_byte = {rec_bits[8], rec_bits[7], rec_bits[6], rec_bits[5], rec_bits[4], rec_bits[3], rec_bits[2], rec_bits[1]};
                case (i)
                    1: exp_byte = exp1;
                    2: exp_byte = exp2;
                    3: exp_byte = exp3;
                    4: exp_byte = exp4;
                    5: exp_byte = exp5;
                    6: exp_byte = exp6;
                    7: exp_byte = exp7;
                    8: exp_byte = exp8;
                    9: exp_byte = exp9;
                    10: exp_byte = exp10;
                    11: exp_byte = exp11;
                    12: exp_byte = exp12;
                    13: exp_byte = exp13;
                    14: exp_byte = exp14;
                    default: exp_byte = 8'h00;
                endcase

                
                if (recv_byte !== exp_byte) begin
                    $display("Char %0d 错误: 预期 0x%0h ('%c'), 为 0x%0h ('%c')", i, exp_byte, exp_byte, recv_byte, recv_byte);
                    errors = errors + 1;
                end else begin
                    $display("Char %0d 正确: 0x%0h ('%c')", i, recv_byte, recv_byte);
                end
            end
            found = 1'b1;
        end
        i = i + 1;
        scan_count = scan_count + 1;
    end

    if (errors == 0) $display("检测正常，通过");
    else $display("出错数为: %0d", errors);

    $finish;
end

endmodule
