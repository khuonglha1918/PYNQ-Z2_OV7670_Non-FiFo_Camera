transcript off
onbreak {quit -force}
onerror {quit -force}
transcript on

vlib work
vlib riviera/xpm
vlib riviera/xil_defaultlib
vlib riviera/proc_sys_reset_v5_0_17

vmap xpm riviera/xpm
vmap xil_defaultlib riviera/xil_defaultlib
vmap proc_sys_reset_v5_0_17 riviera/proc_sys_reset_v5_0_17

vlog -work xpm  -incr "+incdir+../../../../OV7670_3modes_motion_div.gen/sources_1/bd/design_1/ipshared/a9be" "+incdir+../../../../../../../../../Vivado/2025.1/Vivado/data/rsb/busdef" -l xpm -l xil_defaultlib -l proc_sys_reset_v5_0_17 \
"D:/Vivado/2025.1/Vivado/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv" \

vcom -work xpm -93  -incr \
"D:/Vivado/2025.1/Vivado/data/ip/xpm/xpm_VCOMP.vhd" \

vlog -work xil_defaultlib  -incr -v2k5 "+incdir+../../../../OV7670_3modes_motion_div.gen/sources_1/bd/design_1/ipshared/a9be" "+incdir+../../../../../../../../../Vivado/2025.1/Vivado/data/rsb/busdef" -l xpm -l xil_defaultlib -l proc_sys_reset_v5_0_17 \
"../../../bd/design_1/ip/design_1_clk_wiz_0_0/design_1_clk_wiz_0_0_clk_wiz.v" \
"../../../bd/design_1/ip/design_1_clk_wiz_0_0/design_1_clk_wiz_0_0.v" \
"../../../bd/design_1/ipshared/afa8/hdl/encode.v" \
"../../../bd/design_1/ipshared/afa8/hdl/serdes_10_to_1.v" \
"../../../bd/design_1/ipshared/afa8/hdl/srldelay.v" \
"../../../bd/design_1/ipshared/afa8/hdl/hdmi_tx_v1_0.v" \
"../../../bd/design_1/ip/design_1_hdmi_tx_0_0/sim/design_1_hdmi_tx_0_0.v" \

vcom -work proc_sys_reset_v5_0_17 -93  -incr \
"../../../../OV7670_3modes_motion_div.gen/sources_1/bd/design_1/ipshared/9438/hdl/proc_sys_reset_v5_0_vh_rfs.vhd" \

vcom -work xil_defaultlib -93  -incr \
"../../../bd/design_1/ip/design_1_proc_sys_reset_0_0/sim/design_1_proc_sys_reset_0_0.vhd" \

vlog -work xil_defaultlib  -incr -v2k5 "+incdir+../../../../OV7670_3modes_motion_div.gen/sources_1/bd/design_1/ipshared/a9be" "+incdir+../../../../../../../../../Vivado/2025.1/Vivado/data/rsb/busdef" -l xpm -l xil_defaultlib -l proc_sys_reset_v5_0_17 \
"../../../bd/design_1/ip/design_1_top_0_0/sim/design_1_top_0_0.v" \
"../../../bd/design_1/sim/design_1.v" \

vlog -work xil_defaultlib \
"glbl.v"

