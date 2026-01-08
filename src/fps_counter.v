module fps_counter #(parameter CLK24_FREQ = 24_000_000)(
    input  wire       clk_24,
    input  wire       pix_clk,
    input  wire       rst,
    input  wire       cam_vsync,
    output reg  [7:0] fps_value_pix
);

    // Counter in clk_24 domain
    reg [24:0] sec_cnt = 0;
    reg [7:0]  frame_cnt = 0;
    reg [7:0]  fps_value = 0;
    reg        fps_stb = 0;

    // 2FF sync of cam_vsync
    reg cam_vsync_meta, cam_vsync_sync, cam_vsync_prev;

    always @(posedge clk_24 or posedge rst) begin
        if (rst) begin
            cam_vsync_meta <= 0;
            cam_vsync_sync <= 0;
            cam_vsync_prev <= 0;
            sec_cnt        <= 0;
            frame_cnt      <= 0;
            fps_value      <= 0;
            fps_stb        <= 0;
        end else begin
            cam_vsync_meta <= cam_vsync;
            cam_vsync_sync <= cam_vsync_meta;
            cam_vsync_prev <= cam_vsync_sync;

            if (cam_vsync_prev && !cam_vsync_sync)
                frame_cnt <= frame_cnt + 1;

            if (sec_cnt == CLK24_FREQ-1) begin
                sec_cnt   <= 0;
                fps_value <= frame_cnt;
                frame_cnt <= 0;
                fps_stb   <= ~fps_stb;
            end else begin
                sec_cnt <= sec_cnt + 1;
            end
        end
    end

    // CDC: transfer to pix_clk domain
    reg fps_stb_sync0, fps_stb_sync1;

    always @(posedge pix_clk or posedge rst) begin
        if (rst) begin
            fps_stb_sync0  <= 0;
            fps_stb_sync1  <= 0;
            fps_value_pix  <= 0;
        end else begin
            fps_stb_sync0 <= fps_stb;
            fps_stb_sync1 <= fps_stb_sync0;

            if (fps_stb_sync0 != fps_stb_sync1)
                fps_value_pix <= fps_value;
        end
    end

endmodule