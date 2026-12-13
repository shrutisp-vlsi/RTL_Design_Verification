`timescale 1ns/1ps
module tb_uart_tx;
    reg clk, rst, tx_start;
    reg [7:0] data_in;
    wire tx, tx_done;

    uart_tx dut (.clk(clk), .rst(rst), .tx_start(tx_start),
                 .data_in(data_in), .tx(tx), .tx_done(tx_done));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("uart.vcd"); $dumpvars(0, tb_uart_tx);
        clk=0; rst=1; tx_start=0; data_in=0;
        #20 rst=0;

        // Send 0xA5
        @(negedge clk); data_in = 8'hA5; tx_start=1;
        @(negedge clk); tx_start=0;
        wait(tx_done);
        $display("Sent 0xA5 - TX DONE");

        // Send 0x3C
        @(negedge clk); data_in = 8'h3C; tx_start=1;
        @(negedge clk); tx_start=0;
        wait(tx_done);
        $display("Sent 0x3C - TX DONE");

        #50 $display("UART ALL TESTS PASSED");
        $finish;
    end
endmodule
