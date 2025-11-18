`timescale 1ns / 1ps

module send_driver_tb;

reg clk;
reg rst;
reg button;
wire dout;
reg [9:0] rec_bits; // start + 8 data + stop
reg [7:0] recv_byte;
integer j;

// DUT
send_driver uut (
    .clk(clk),
    .rst(rst),
    .button(button),
    .dout(dout)
);

localparam real CLOCK_FREQ = 100*1e6;
localparam real PERIOD = 1e9/CLOCK_FREQ; // ns
localparam integer BAUD_RATE = 9600;
localparam integer BIT_TICKS = CLOCK_FREQ/BAUD_RATE; // ~10416

always #(PERIOD/2) clk = ~clk;

initial begin
    clk = 0;
    rst = 1;
    button = 0;

    // vcd
    //$dumpfile("build/send_driver_tb.vcd");
    //$dumpvars(0, send_driver_tb);

    // reset
    #(100*PERIOD);
    rst = 0;
    #(100*PERIOD);

    // assert button for 200 ms to pass debounce
    button = 1'b1;
    #(80000);
    button = 0;
    #(100);
    button=1;
    #(120000);
    button=0;
    #(2000)
    button = 1;
    #(200_000_00); // 200 ms
    button = 1'b0;

    // observe dout for a while (50 ms)
    #(50_000_000);

    $display("Testbench finished");
    $finish;
end

// monitor dout changes
reg prev_dout;
always @(posedge clk) begin
    prev_dout <= prev_dout;
    if (dout !== prev_dout) begin
        $display("%0t dout -> %b", $time, dout);
        prev_dout <= dout;
    end
end

// UART monitor: decode serial stream into bytes and print ASCII
initial begin
    forever begin
        // wait for start bit (dout goes low)
        @(negedge dout);
        // wait half bit to sample middle of start then whole bits
        #((BIT_TICKS) * PERIOD / 2.0);
        rec_bits[0] = dout;
        for (j = 1; j < 10; j = j + 1) begin
            #((BIT_TICKS) * PERIOD);
            rec_bits[j] = dout;
        end
        // assemble byte (LSB first: bits 1..8)
        recv_byte = {rec_bits[8], rec_bits[7], rec_bits[6], rec_bits[5], rec_bits[4], rec_bits[3], rec_bits[2], rec_bits[1]};
        $display("%0t UART recv: 0x%0h ('%c')", $time, recv_byte, recv_byte);
    end
end

endmodule
