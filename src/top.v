module top(
    input  wire       pix_clk,         // main clock
    input  wire       rst,
    input  wire       btn0,
    input  wire       btn1,
    
    output wire [7:0] red,
    output wire [7:0] green,
    output wire [7:0] blue,
    output wire       hsync,
    output wire       vsync,
    output wire       vde,

    input  wire [7:0] cam_data,
    input  wire       cam_pclk,        // camera clock
    input  wire       cam_vsync,
    input  wire       cam_href,
    output wire       cam_xclk,
    output wire       cam_reset,
    output wire       cam_pwdn,
    output wire       cam_sioc,
    inout  wire       cam_siod,

    input  wire       clk_24           // SCCB clock
);

    parameter H_ACTIVE = 1280, H_FP = 110, H_SYNC = 40, H_BP = 220, H_TOTAL = 1650;
    parameter V_ACTIVE = 720,  V_FP = 5,   V_SYNC = 5,  V_BP = 20,  V_TOTAL = 750;
    parameter FB_W = 320, FB_H = 240;

    assign cam_xclk  = clk_24;
    assign cam_reset = ~rst;
    assign cam_pwdn  = 1'b0;

    //----------------------------------------------------------
    // Internal signals
    //----------------------------------------------------------
    wire [10:0] h_cnt;
    wire [9:0]  v_cnt;
    wire        btn0_edge, btn1_edge;
    wire [7:0]  fps_value;
    wire [15:0] fb_rd_data, fb_wr_data;
    wire [16:0] fb_rd_addr, fb_wr_addr;
    wire        fb_wr_en;
    wire        osd_pixel, osd_region;
    
    reg         mode_fullscreen = 1'b1;
    reg [1:0]   img_mode = 2'd0;

    //----------------------------------------------------------
    // Timing Generator
    //----------------------------------------------------------
    timing_generator #(
        .H_ACTIVE(H_ACTIVE), .H_FP(H_FP), .H_SYNC(H_SYNC), .H_BP(H_BP), .H_TOTAL(H_TOTAL),
        .V_ACTIVE(V_ACTIVE), .V_FP(V_FP), .V_SYNC(V_SYNC), .V_BP(V_BP), .V_TOTAL(V_TOTAL)
    ) timing_gen (
        .pix_clk(pix_clk),
        .rst(rst),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .hsync(hsync),
        .vsync(vsync),
        .vde(vde)
    );

    //----------------------------------------------------------
    // Button Debouncers
    //----------------------------------------------------------
    button_debouncer btn0_db (
        .clk(pix_clk),
        .rst(rst),
        .btn(btn0),
        .btn_falling_edge(btn0_edge)
    );

    button_debouncer btn1_db (
        .clk(pix_clk),
        .rst(rst),
        .btn(btn1),
        .btn_falling_edge(btn1_edge)
    );

    always @(posedge pix_clk or posedge rst) begin
        if (rst) begin
            mode_fullscreen <= 1'b1;
            img_mode        <= 2'd0;
        end else begin
            if (btn0_edge)
                mode_fullscreen <= ~mode_fullscreen;
            if (btn1_edge)
                img_mode <= img_mode + 1'b1;
        end
    end

    //----------------------------------------------------------
    // FPS Counter
    //----------------------------------------------------------
    fps_counter #(
        .CLK24_FREQ(24_000_000)
    ) fps_cnt (
        .clk_24(clk_24),
        .pix_clk(pix_clk),
        .rst(rst),
        .cam_vsync(cam_vsync),
        .fps_value_pix(fps_value)
    );

    //----------------------------------------------------------
    // Frame Buffer
    //----------------------------------------------------------
    frame_buffer #(
        .FB_W(FB_W),
        .FB_H(FB_H)
    ) fb (
        .wr_clk(cam_pclk),
        .rd_clk(pix_clk),
        .wr_data(fb_wr_data),
        .wr_addr(fb_wr_addr),
        .wr_en(fb_wr_en),
        .rd_addr(fb_rd_addr),
        .rd_data(fb_rd_data)
    );

    //----------------------------------------------------------
    // Camera Capture
    //----------------------------------------------------------
    camera_capture cam_cap (
        .cam_pclk(cam_pclk),
        .rst(rst),
        .cam_data(cam_data),
        .cam_vsync(cam_vsync),
        .cam_href(cam_href),
        .wr_data(fb_wr_data),
        .wr_addr(fb_wr_addr),
        .wr_en(fb_wr_en)
    );

    //----------------------------------------------------------
    // Display Coordinate Calculation
    //----------------------------------------------------------
    localparam DISP_W_640 = 640, DISP_H_640 = 480;
    localparam X_OFF_640  = (H_ACTIVE - DISP_W_640)/2;
    localparam Y_OFF_640  = (V_ACTIVE - DISP_H_640)/2;

    wire in_disp_full = (h_cnt < H_ACTIVE) && (v_cnt < V_ACTIVE);
    wire [8:0] fb_x_full = h_cnt >> 2;
    wire [7:0] fb_y_full = v_cnt / 3;

    wire in_disp_640 = (h_cnt >= X_OFF_640) && (h_cnt < X_OFF_640 + DISP_W_640) &&
                       (v_cnt >= Y_OFF_640) && (v_cnt < Y_OFF_640 + DISP_H_640);
    wire [8:0] fb_x_640 = (h_cnt - X_OFF_640) >> 1;
    wire [7:0] fb_y_640 = (v_cnt - Y_OFF_640) >> 1;

    wire in_disp = mode_fullscreen ? in_disp_full : in_disp_640;
    wire [8:0] fb_x = mode_fullscreen ? fb_x_full : fb_x_640;
    wire [7:0] fb_y = mode_fullscreen ? fb_y_full : fb_y_640;

    // Flip image vertically
    reg [16:0] fb_rd_addr_reg;
    always @(posedge pix_clk or posedge rst) begin
        if (rst)
            fb_rd_addr_reg <= 0;
        else if (in_disp)
            fb_rd_addr_reg <= ((FB_H - 1) - fb_y) * FB_W + ((FB_W - 1) - fb_x);
    end
    assign fb_rd_addr = fb_rd_addr_reg;

    reg in_disp_d1, in_disp_d2;
    always @(posedge pix_clk) begin
        in_disp_d1 <= in_disp;
        in_disp_d2 <= in_disp_d1;
    end

    //----------------------------------------------------------
    // RGB Decode
    //----------------------------------------------------------
    wire [7:0] cam_r = {fb_rd_data[15:11], fb_rd_data[15:13]};
    wire [7:0] cam_g = {fb_rd_data[10:5],  fb_rd_data[10:9]};
    wire [7:0] cam_b = {fb_rd_data[4:0],   fb_rd_data[4:2]};

    wire [9:0] gray_sum = cam_r + {cam_g,1'b0} + cam_b;
    wire [7:0] cam_gray = gray_sum[9:2];

    //----------------------------------------------------------
    // OSD Generator
    //----------------------------------------------------------
    wire osd_pixel_raw, osd_region_raw;
    
    osd_generator #(
        .H_ACTIVE(H_ACTIVE)
    ) osd_gen (
        .pix_clk(pix_clk),
        .rst(rst),
        .vde(vde),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .img_mode(img_mode),
        .fps_value(fps_value),
        .osd_pixel(osd_pixel_raw),
        .osd_region(osd_region_raw)
    );

    // Delay OSD to align with pixel pipeline
    reg osd_region_d1, osd_region_d2;
    reg osd_pixel_d1, osd_pixel_d2;
    always @(posedge pix_clk) begin
        osd_region_d1 <= osd_region_raw;
        osd_region_d2 <= osd_region_d1;
        osd_pixel_d1  <= osd_pixel_raw;
        osd_pixel_d2  <= osd_pixel_d1;
    end

    //----------------------------------------------------------
    // Image Processing & Output
    //----------------------------------------------------------
    reg [7:0] prev_gray_h, curr_gray;
    
    always @(posedge pix_clk or posedge rst) begin
        if (rst)
            curr_gray <= 8'd0;
        else
            curr_gray <= cam_gray;
    end

    wire [8:0] diff_raw = (curr_gray > prev_gray_h) ? (curr_gray - prev_gray_h) : (prev_gray_h - curr_gray);
    wire [8:0] diff_thr = (diff_raw > 6) ? diff_raw : 9'd0;
    wire [11:0] diff_amp = {3'b000, diff_thr} << 4;
    wire [7:0] edge_val = (diff_amp > 12'd255) ? 8'd255 : diff_amp[7:0];

    always @(posedge pix_clk or posedge rst) begin
        if (rst)
            prev_gray_h <= 8'd0;
        else if (in_disp_d2)
            prev_gray_h <= curr_gray;
        else
            prev_gray_h <= 8'd0;
    end

    reg [7:0] red_reg, green_reg, blue_reg;
    
    always @(posedge pix_clk or posedge rst) begin
        if (rst) begin
            red_reg   <= 0;
            green_reg <= 0;
            blue_reg  <= 0;
        end else if (vde) begin
            if (osd_region_d2 && osd_pixel_d2) begin
                red_reg   <= 8'hFF;
                green_reg <= 8'hFF;
                blue_reg  <= 8'hFF;
            end
            else if (in_disp_d2) begin
                case (img_mode)
                    2'd0: begin
                        red_reg   <= cam_r;
                        green_reg <= cam_g;
                        blue_reg  <= cam_b;
                    end
                    2'd1: begin
                        red_reg   <= curr_gray;
                        green_reg <= curr_gray;
                        blue_reg  <= curr_gray;
                    end
                    2'd2: begin
                        red_reg   <= edge_val;
                        green_reg <= edge_val;
                        blue_reg  <= edge_val;
                    end
                    default: begin
                        red_reg   <= cam_r;
                        green_reg <= cam_g;
                        blue_reg  <= cam_b;
                    end
                endcase
            end else begin
                red_reg   <= 8'h30;
                green_reg <= 8'h30;
                blue_reg  <= 8'h30;
            end
        end else begin
            red_reg   <= 0;
            green_reg <= 0;
            blue_reg  <= 0;
        end
    end

    assign red   = red_reg;
    assign green = green_reg;
    assign blue  = blue_reg;

    //----------------------------------------------------------
    // SCCB Configurator
    //----------------------------------------------------------
    wire config_done_internal;
    
    sccb_configurator sccb_cfg (
        .clk_24(clk_24),
        .rst(rst),
        .cam_sioc(cam_sioc),
        .cam_siod(cam_siod),
        .config_done(config_done_internal)
    );

endmodule