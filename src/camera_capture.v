module camera_capture(
    input  wire        cam_pclk,
    input  wire        rst,
    input  wire [7:0]  cam_data,
    input  wire        cam_vsync,
    input  wire        cam_href,
    output reg  [15:0] wr_data,
    output reg  [16:0] wr_addr,
    output reg         wr_en
);

    reg [7:0]  byte_buf;
    reg        byte_sel;
    reg        cam_vsync_d;
    reg [9:0]  pixel_cnt;
    reg [8:0]  line_cnt;
    reg [16:0] cap_addr;

    always @(posedge cam_pclk or posedge rst) begin
        if (rst) begin
            byte_sel    <= 0;
            byte_buf    <= 0;
            cap_addr    <= 0;
            wr_en       <= 0;
            wr_data     <= 0;
            wr_addr     <= 0;
            cam_vsync_d <= 0;
            pixel_cnt   <= 0;
            line_cnt    <= 0;
        end 
        else begin
            cam_vsync_d <= cam_vsync;
            wr_en       <= 0;

            if (cam_vsync_d && !cam_vsync) begin
                cap_addr  <= 0;
                byte_sel  <= 0;
                pixel_cnt <= 0;
                line_cnt  <= 0;
            end

            if (cam_href && !cam_vsync) begin
                if (!byte_sel) begin
                    byte_buf <= cam_data;
                    byte_sel <= 1;
                end
                else begin
                    // 2x downscale: every other pixel and line
                    if (pixel_cnt[0] == 0 && line_cnt[0] == 0) begin
                        wr_data  <= {byte_buf, cam_data};
                        wr_addr  <= cap_addr;
                        wr_en    <= (cap_addr < 76800);
                        cap_addr <= cap_addr + 1;
                    end
                    pixel_cnt <= pixel_cnt + 1;
                    byte_sel  <= 0;
                end
            end 
            else begin
                if (pixel_cnt > 0) begin
                    line_cnt  <= line_cnt + 1;
                    pixel_cnt <= 0;
                end
                byte_sel <= 0;
            end
        end
    end

endmodule