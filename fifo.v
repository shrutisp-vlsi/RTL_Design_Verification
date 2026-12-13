// FIFO Design - 16 Depth, 8-bit Data
module fifo (
    input clk, rst,
    input wr_en, rd_en,
    input [7:0] data_in,
    output reg [7:0] data_out,
    output full, empty
);
    reg [7:0] mem [0:15];
    reg [4:0] wr_ptr, rd_ptr;
    reg [4:0] count;

    assign full = (count == 16);
    assign empty = (count == 0);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            wr_ptr <= 0; rd_ptr <= 0; count <= 0; data_out <= 0;
        end else begin
            if (wr_en && !full) begin
                mem[wr_ptr[3:0]] <= data_in;
                wr_ptr <= wr_ptr + 1;
                count <= count + 1;
            end
            if (rd_en && !empty) begin
                data_out <= mem[rd_ptr[3:0]];
                rd_ptr <= rd_ptr + 1;
                count <= count - 1;
            end
        end
    end
endmodule
