module ex1_nonblock(
    input  clk,
    input  rst,
    output [3:0] data
);
    reg [3:0] cnt;   
    always @(posedge clk or posedge rst)
    begin
        if(rst) cnt <=0;
        else begin
            cnt <= 5;
            cnt <= cnt + 1'b1;
        end
    end

    assign data = cnt;

endmodule