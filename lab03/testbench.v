`timescale 1ns/1ps

module testbench();

reg         clk;        
reg         rst;        
reg         button;     
reg  [1:0]  freq_set;   
reg         dir_set;    
wire [7:0]  led;        


counter #(
    .DIV_1MS   (24'd9),      // 1000KHz
    .DIV_10MS  (24'd99),     // 100KHz
    .DIV_50MS  (25'd499),    // 20KHz
    .DIV_200MS (25'd1999)    // 5KHz

)u_counter (
    .clk      (clk),
    .rst      (rst),
    .button   (button),
    .freq_set (freq_set),
    .dir_set  (dir_set),
    .led      (led)
);
//100MHz时钟
initial begin
    clk = 1'b0;
    forever #5 clk = ~clk; 
end


initial begin
    rst = 1'b1;         
    button = 1'b0;
    freq_set = 2'b11;   
    dir_set = 1'b0;    
    #100;              

    // 测试1：复位
    #50;  // 保持复位状态
    rst = 1'b0; 
    #100;

    // 测试2：右移完整周期

    button = 1'b1;
    #10;
    button = 1'b0;

    #100;  
    #100;  
    #100;  
    #100;  
    #100;  
    #100;  
    #100;  
    #100;  
    #100;
    #100;
    #50;

    // 测试3：button
    dir_set = 1'b0;
    freq_set = 2'b11;

    button = 1'b1;
    #10;
    button = 1'b0;
    #100;

    button = 1'b1;
    #10;
    button = 1'b0;
    #100;

    button = 1'b1;
    #10;
    button = 1'b0;
    #100;
    #50;

    // 测试4：再次
    rst = 1'b1;
    #50;
    rst = 1'b0;
    #50;

    // 测试5：freq=2
    freq_set = 2'b10;
    dir_set = 1'b0;
    button = 1'b1;
    button = 1'b0;


    #1000;
    #1000;
    #1000;
    #50;


    // 测试6： 方向改变
    freq_set = 2'b11;
    dir_set=1'b1;
    #100;
    #100;
    #100;
    #50;
    
    $finish;
end

endmodule