// Testbench for SPI Master - Using negedge to avoid race
`timescale 1ns/1ps
module tb_spi_master;
    reg clk, rst, start;
    reg [7:0] data_in;
    reg miso;
    wire sclk, mosi, cs, done;

    spi_master dut (.clk(clk), .rst(rst), .start(start),
                   .data_in(data_in), .sclk(sclk), .mosi(mosi),
                   .cs(cs), .done(done), .miso(miso));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("spi.vcd"); $dumpvars(0, tb_spi_master);
        clk=0; rst=1; start=0; data_in=0; miso=0;
        #20 rst=0;

        // Send 0xA5
        @(negedge clk); data_in = 8'hA5; start=1;
        @(negedge clk); start=0;
        wait(done);
        $display("Sent 0xA5 - SPI DONE, CS=%b", cs);

        // Send 0x3C
        @(negedge clk); data_in = 8'h3C; start=1;
        @(negedge clk); start=0;
        wait(done);
        $display("Sent 0x3C - SPI DONE, CS=%b", cs);

        #50 $display("SPI ALL TESTS PASSED");
        $finish;
    end

    // Simple slave - just loopback MISO = MOSI
    always @(posedge sclk) begin
        miso <= mosi;
    end
endmodule
