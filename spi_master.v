// SPI Master - 8-bit, CPOL=0, CPHA=0, MSB First
module spi_master (
    input clk, rst,
    input start,
    input [7:0] data_in,
    output reg sclk,
    output reg mosi,
    output reg cs,
    output reg done,
    input miso
);
    parameter IDLE = 2'b00, TRANSFER = 2'b01, FINISH = 2'b10;
    reg [1:0] state;
    reg [3:0] bit_cnt;
    reg [7:0] tx_reg;
    reg [7:0] rx_reg;
    reg [3:0] clk_div;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE; sclk <= 0; mosi <= 0; cs <= 1;
            done <= 0; bit_cnt <= 0; clk_div <= 0;
        end else begin
            case (state)
                IDLE: begin
                    sclk <= 0; cs <= 1; done <= 0;
                    if (start) begin
                        tx_reg <= data_in;
                        cs <= 0; // Select slave
                        bit_cnt <= 7;
                        state <= TRANSFER;
                        clk_div <= 0;
                    end
                end
                TRANSFER: begin
                    if (clk_div == 4) begin
                        clk_div <= 0;
                        sclk <= ~sclk;
                        if (sclk == 0) begin
                            // Rising edge - send bit
                            mosi <= tx_reg[bit_cnt];
                        end else begin
                            // Falling edge - sample MISO
                            rx_reg[bit_cnt] <= miso;
                            if (bit_cnt == 0) state <= FINISH;
                            else bit_cnt <= bit_cnt - 1;
                        end
                    end else begin
                        clk_div <= clk_div + 1;
                    end
                end
                FINISH: begin
                    cs <= 1; sclk <= 0; done <= 1;
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule
