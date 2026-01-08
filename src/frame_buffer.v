module frame_buffer #(parameter FB_W = 320, FB_H = 240)(
    input  wire        wr_clk,
    input  wire        rd_clk,
    input  wire [15:0] wr_data,
    input  wire [16:0] wr_addr,
    input  wire        wr_en,
    input  wire [16:0] rd_addr,
    output reg  [15:0] rd_data
);

    localparam BUF_SIZE = FB_W * FB_H;          // 320 x 240 = 76800

    reg [15:0] frame_buf [0:BUF_SIZE-1];

    always @(posedge wr_clk) begin
        if (wr_en && wr_addr < BUF_SIZE)
            frame_buf[wr_addr] <= wr_data;
    end

    always @(posedge rd_clk) begin
        rd_data <= frame_buf[rd_addr];
    end

endmodule