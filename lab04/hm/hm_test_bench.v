`timescale 1ns/1ps
module ex1_tb;
  reg clk;
  reg rst;
  wire [3:0] data;

  ex1_nonblock  u_ex1_nonblock (  // 注意例化的模块与RTL代码一致
    .clk(clk),
    .rst(rst),
    .data(data)
  );

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        #10;
        rst = 1'b0;
    end

    always #5  clk = ! clk;

endmodule