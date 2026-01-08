//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2025.1 (win64) Build 6140274 Thu May 22 00:12:29 MDT 2025
//Date        : Wed Dec 24 11:36:01 2025
//Host        : DESKTOP-JGLSMSD running 64-bit major release  (build 9200)
//Command     : generate_target design_1.bd
//Design      : design_1
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CORE_GENERATION_INFO = "design_1,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=design_1,x_ipVersion=1.00.a,x_ipLanguage=VERILOG,numBlks=4,numReposBlks=4,numNonXlnxBlks=1,numHierBlks=0,maxHierDepth=0,numSysgenBlks=0,numHlsBlks=0,numHdlrefBlks=1,numPkgbdBlks=0,bdsource=USER,da_board_cnt=3,da_clkrst_cnt=4,synth_mode=None}" *) (* HW_HANDOFF = "design_1.hwdef" *) 
module design_1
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
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 CLK.TMDS_CLK_N_0 CLK" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME CLK.TMDS_CLK_N_0, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, INSERT_VIP 0, PHASE 0.0" *) output TMDS_CLK_N_0;
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 CLK.TMDS_CLK_P_0 CLK" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME CLK.TMDS_CLK_P_0, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, INSERT_VIP 0, PHASE 0.0" *) output TMDS_CLK_P_0;
  output [2:0]TMDS_DATA_N_0;
  output [2:0]TMDS_DATA_P_0;
  input btn0_0;
  input btn1_0;
  input [7:0]cam_data_0;
  input cam_href_0;
  input cam_pclk_0;
  output cam_pwdn_0;
  (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 RST.CAM_RESET_0 RST" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME RST.CAM_RESET_0, INSERT_VIP 0, POLARITY ACTIVE_LOW" *) output cam_reset_0;
  output cam_sioc_0;
  inout cam_siod_0;
  input cam_vsync_0;
  output cam_xclk_0;
  (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 RST.RESET_RTL RST" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME RST.RESET_RTL, INSERT_VIP 0, POLARITY ACTIVE_HIGH" *) input reset_rtl;
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 CLK.SYS_CLOCK CLK" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME CLK.SYS_CLOCK, CLK_DOMAIN design_1_sys_clock, FREQ_HZ 125000000, FREQ_TOLERANCE_HZ 0, INSERT_VIP 0, PHASE 0.0" *) input sys_clock;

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
  wire clk_wiz_0_clk_24;
  wire clk_wiz_0_locked;
  wire clk_wiz_0_pix_clk;
  wire clk_wiz_0_pix_clkx5;
  wire [0:0]proc_sys_reset_0_peripheral_reset;
  wire reset_rtl;
  wire sys_clock;
  wire [7:0]top_0_blue;
  wire [7:0]top_0_green;
  wire top_0_hsync;
  wire [7:0]top_0_red;
  wire top_0_vde;
  wire top_0_vsync;

  design_1_clk_wiz_0_0 clk_wiz_0
       (.clk_24(clk_wiz_0_clk_24),
        .clk_in1(sys_clock),
        .locked(clk_wiz_0_locked),
        .pix_clk(clk_wiz_0_pix_clk),
        .pix_clkx5(clk_wiz_0_pix_clkx5),
        .reset(reset_rtl));
  design_1_hdmi_tx_0_0 hdmi_tx_0
       (.TMDS_CLK_N(TMDS_CLK_N_0),
        .TMDS_CLK_P(TMDS_CLK_P_0),
        .TMDS_DATA_N(TMDS_DATA_N_0),
        .TMDS_DATA_P(TMDS_DATA_P_0),
        .blue(top_0_blue),
        .green(top_0_green),
        .hsync(top_0_hsync),
        .pix_clk(clk_wiz_0_pix_clk),
        .pix_clk_locked(clk_wiz_0_locked),
        .pix_clkx5(clk_wiz_0_pix_clkx5),
        .red(top_0_red),
        .rst(proc_sys_reset_0_peripheral_reset),
        .vde(top_0_vde),
        .vsync(top_0_vsync));
  design_1_proc_sys_reset_0_0 proc_sys_reset_0
       (.aux_reset_in(1'b1),
        .dcm_locked(clk_wiz_0_locked),
        .ext_reset_in(reset_rtl),
        .mb_debug_sys_rst(1'b0),
        .peripheral_reset(proc_sys_reset_0_peripheral_reset),
        .slowest_sync_clk(clk_wiz_0_pix_clk));
  design_1_top_0_0 top_0
       (.blue(top_0_blue),
        .btn0(btn0_0),
        .btn1(btn1_0),
        .cam_data(cam_data_0),
        .cam_href(cam_href_0),
        .cam_pclk(cam_pclk_0),
        .cam_pwdn(cam_pwdn_0),
        .cam_reset(cam_reset_0),
        .cam_sioc(cam_sioc_0),
        .cam_siod(cam_siod_0),
        .cam_vsync(cam_vsync_0),
        .cam_xclk(cam_xclk_0),
        .clk_24(clk_wiz_0_clk_24),
        .green(top_0_green),
        .hsync(top_0_hsync),
        .pix_clk(clk_wiz_0_pix_clk),
        .red(top_0_red),
        .rst(proc_sys_reset_0_peripheral_reset),
        .vde(top_0_vde),
        .vsync(top_0_vsync));
endmodule
