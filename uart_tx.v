// UART Transmitter - 8-bit Data, 1 Start, 1 Stop, No Parity
// Baud: 9600, Clock: 50MHz - For EDA we use Baud Tick
module uart_tx (
    input clk, rst,
    input tx_start,
    input [7:0] data_in,
    output reg tx,
    output reg tx_done
);
    parameter IDLE = 2'b00, START = 2'b01, DATA = 2'b10, STOP = 2'b11;
    reg [1:0] state;
    reg [3:0] bit_index;
    reg [7:0] data_reg;
    reg [13:0] baud_count; // For simulation - small count
    reg baud_tick;

    // Baud Tick Generator - for simulation
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            baud_count <= 0; baud_tick <= 0;
        end else begin
            if (baud_count == 10) begin
                baud_count <= 0; baud_tick <= 1;
            end else begin
                baud_count <= baud_count + 1; baud_tick <= 0;
            end
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE; tx <= 1; tx_done <= 0; bit_index <= 0;
        end else begin
            case (state)
                IDLE: begin
                    tx <= 1; tx_done <= 0;
                    if (tx_start) begin
                        data_reg <= data_in;
                        state <= START; bit_index <= 0;
                    end
                end
                START: begin
                    tx <= 0; // Start bit
                    if (baud_tick) state <= DATA;
                end
                DATA: begin
                    tx <= data_reg[bit_index];
                    if (baud_tick) begin
                        if (bit_index == 7) state <= STOP;
                        else bit_index <= bit_index + 1;
                    end
                end
                STOP: begin
                    tx <= 1; // Stop bit
                    if (baud_tick) begin
                        state <= IDLE; tx_done <= 1;
                    end
                end
            endcase
        end
    end
endmodule
