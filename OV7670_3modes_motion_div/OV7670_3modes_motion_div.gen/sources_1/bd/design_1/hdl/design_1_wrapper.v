//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2025.1 (win64) Build 6140274 Thu May 22 00:12:29 MDT 2025
//Date        : Wed Dec 24 11:36:01 2025
//Host        : DESKTOP-JGLSMSD running 64-bit major release  (build 9200)
//Command     : generate_target design_1_wrapper.bd
//Design      : design_1_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module design_1_wrapper
   (TMDS_CLK_N_0,
    TMDS_CLK_P_0,
    TMDS_DATA_N_0,
    TMDS_DATA_P_0,
    btn0_0,
    btn1_0,
    cam_data_0,
    cam_href_0,
    cam_pclk_0,
    cam_pwdn_0,
    cam_reset_0,
    cam_sioc_0,
    cam_siod_0,
    cam_vsync_0,
    cam_xclk_0,
    reset_rtl,
    sys_clock);
  output TMDS_CLK_N_0;
  output TMDS_CLK_P_0;
  output [2:0]TMDS_DATA_N_0;
  output [2:0]TMDS_DATA_P_0;
  input btn0_0;
  input btn1_0;
  input [7:0]cam_data_0;
  input cam_href_0;
  input cam_pclk_0;
  output cam_pwdn_0;
  output cam_reset_0;
  output cam_sioc_0;
  inout cam_siod_0;
  input cam_vsync_0;
  output cam_xclk_0;
  input reset_rtl;
  input sys_clock;

  wire TMDS_CLK_N_0;
  wire TMDS_CLK_P_0;
  wire [2:0]TMDS_DATA_N_0;
  wire [2:0]TMDS_DATA_P_0;
  wire btn0_0;
  wire btn1_0;
  wire [7:0]cam_data_0;
  wire cam_href_0;
  wire cam_pclk_0;
  wire cam_pwdn_0;
  wire cam_reset_0;
  wire cam_sioc_0;
  wire cam_siod_0;
  wire cam_vsync_0;
  wire cam_xclk_0;
  wire reset_rtl;
  wire sys_clock;

  design_1 design_1_i
       (.TMDS_CLK_N_0(TMDS_CLK_N_0),
        .TMDS_CLK_P_0(TMDS_CLK_P_0),
        .TMDS_DATA_N_0(TMDS_DATA_N_0),
        .TMDS_DATA_P_0(TMDS_DATA_P_0),
        .btn0_0(btn0_0),
        .btn1_0(btn1_0),
        .cam_data_0(cam_data_0),
        .cam_href_0(cam_href_0),
        .cam_pclk_0(cam_pclk_0),
        .cam_pwdn_0(cam_pwdn_0),
        .cam_reset_0(cam_reset_0),
        .cam_sioc_0(cam_sioc_0),
        .cam_siod_0(cam_siod_0),
        .cam_vsync_0(cam_vsync_0),
        .cam_xclk_0(cam_xclk_0),
        .reset_rtl(reset_rtl),
        .sys_clock(sys_clock));
endmodule
