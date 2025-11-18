module reg8file (
    input  wire clk,  
    input  wire clr,    
    input  wire en,
    input  wire [7:0] d,
    input  wire [2:0] wsel,
    input  wire [2:0] rsel,
    output reg  [7:0] q    
);

reg [7:0] regfile [0:7];



always @(posedge clk or posedge clr) begin
    if (clr) begin: resetblock
        integer i;
        for (i = 0; i < 8; i = i + 1) begin
            regfile[i] <= 8'b0;
        end
    end else if (en) begin 
        regfile[wsel] <= d;
        q <= regfile[rsel];
    end

end

always @(*) begin
        q <= regfile[rsel];
    end
    

endmodule
