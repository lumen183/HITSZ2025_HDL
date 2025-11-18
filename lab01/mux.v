`timescale 1ns/1ps


module mux(
    input en,
    input mux_sel,
    input [3:0] input_a,
    input [3:0] input_b,
    output reg [3:0] output_c
);

always @* begin
    if (!en) begin
        output_c = 4'b1111;
    end else begin
        if (mux_sel) begin
            output_c = input_a + input_b;
        end else begin
            output_c = input_a - input_b;
        end
    end
end  

endmodule



