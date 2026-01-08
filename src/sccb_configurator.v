module sccb_configurator(
    input  wire clk_24,
    input  wire rst,
    output reg  cam_sioc,
    inout  wire cam_siod,
    output reg  config_done
);

    reg [8:0] clk_div;
    wire sccb_tick = (clk_div == 0);

    always @(posedge clk_24 or posedge rst) begin
        if (rst)
            clk_div <= 0;
        else
            clk_div <= clk_div + 1;
    end

    reg siod_reg;
    reg siod_oe;
    assign cam_siod = siod_oe ? siod_reg : 1'bz;

    // Register ROM
    reg [15:0] reg_rom;
    reg [5:0]  reg_idx;

always @(*) begin
        case (reg_idx)
            // Overall config & Reset
            6'd0:  reg_rom = 16'h1280; // COM7: Reset all registers
            6'd1:  reg_rom = 16'h1280; // COM7: Reset again (ensure clean state)
            6'd2:  reg_rom = 16'h1104; // CLKRC: Use external clock, prescaler=4
            6'd3:  reg_rom = 16'h3A04; // TSLB: CRITICAL - Set UV sequence for correct RGB order
            6'd4:  reg_rom = 16'h1204; // COM3: Enable scaling
            6'd5:  reg_rom = 16'h40D0; // COM15: RGB565 output, full 0-255 range
            
            // White Balance
            6'd6:  reg_rom = 16'h6B4A; // AWBCtrl1: Advanced AWB
            6'd7:  reg_rom = 16'h0140; // BLUE gain - increase blue
            6'd8:  reg_rom = 16'h0240; // RED gain - decrease red (was 0x50)
            6'd9:  reg_rom = 16'h1305; // COM8: Disable AWB first
            
            // Color Matrix
            6'd10: reg_rom = 16'h4F30; // MTX1 - reduce (was 0x80)
            6'd11: reg_rom = 16'h5034; // MTX2
            6'd12: reg_rom = 16'h510C; // MTX3
            6'd13: reg_rom = 16'h5217; // MTX4
            6'd14: reg_rom = 16'h5329; // MTX5
            6'd15: reg_rom = 16'h5430; // MTX6
            6'd16: reg_rom = 16'h581E; // MTXS - matrix sign bits
            
            // Windowing/Timings
            6'd17: reg_rom = 16'h0C00; // COM12
            6'd18: reg_rom = 16'h3E00; // COM14
            6'd19: reg_rom = 16'h8C00; // RGB444 disable
            6'd20: reg_rom = 16'h0400; // COM1
            6'd21: reg_rom = 16'h1713; // HSTART
            6'd22: reg_rom = 16'h1801; // HSTOP  
            6'd23: reg_rom = 16'h32B6; // HREF
            6'd24: reg_rom = 16'h1902; // VSTART
            6'd25: reg_rom = 16'h1A7A; // VSTOP
            6'd26: reg_rom = 16'h030A; // VREF
            
            // Exposure & Saturation
            6'd27: reg_rom = 16'hA202; // Scaling factor
            6'd28: reg_rom = 16'h1305; // keep AWB disabled
            6'd29: reg_rom = 16'h1440; // COM9: Auto gain max 8x
            6'd30: reg_rom = 16'h3DC0; // COM13
            
            6'd31:   reg_rom = 16'hFFFF; // End marker
            default: reg_rom = 16'hFFFF;
        endcase
    end

    // State machine
    reg [3:0]  state;
    reg [23:0] delay_cnt;
    reg [1:0]  byte_idx;
    reg [3:0]  bit_idx;
    reg [7:0]  shift_reg;

    localparam IDLE = 0, INIT_DELAY = 1, START = 2, SEND_BIT = 3, SEND_BIT_H = 4;
    localparam ACK = 5, ACK_H = 6, STOP = 7, STOP_H = 8, NEXT_REG = 9, DONE = 10;

    always @(posedge clk_24 or posedge rst) begin
        if (rst) begin
            state       <= IDLE;
            cam_sioc    <= 1;
            siod_reg    <= 1;
            siod_oe     <= 1;
            delay_cnt   <= 0;
            reg_idx     <= 0;
            byte_idx    <= 0;
            bit_idx     <= 0;
            shift_reg   <= 0;
            config_done <= 0;
        end 
        else if (sccb_tick) begin
            case (state)
                IDLE: begin
                    cam_sioc  <= 1;
                    siod_reg  <= 1;
                    siod_oe   <= 1;
                    delay_cnt <= 24'd200000;
                    state     <= INIT_DELAY;
                end

                INIT_DELAY: begin
                    if (delay_cnt > 0)
                        delay_cnt <= delay_cnt - 1;
                    else
                        state <= START;
                end

                START: begin
                    cam_sioc  <= 1;
                    siod_reg  <= 0;
                    siod_oe   <= 1;
                    byte_idx  <= 0;
                    bit_idx   <= 7;
                    shift_reg <= 8'h42;
                    state     <= SEND_BIT;
                end

                SEND_BIT: begin
                    cam_sioc  <= 0;
                    siod_reg  <= shift_reg[7];
                    siod_oe   <= 1;
                    state     <= SEND_BIT_H;
                end

                SEND_BIT_H: begin
                    cam_sioc <= 1;
                    if (bit_idx > 0) begin
                        bit_idx   <= bit_idx - 1;
                        shift_reg <= {shift_reg[6:0], 1'b0};
                        state     <= SEND_BIT;
                    end 
                    else begin
                        state <= ACK;
                    end
                end

                ACK: begin
                    cam_sioc <= 0;
                    siod_oe  <= 0;
                    state    <= ACK_H;
                end

                ACK_H: begin
                    cam_sioc <= 1;
                    siod_oe  <= 1;
                    byte_idx <= byte_idx + 1;
                    bit_idx  <= 7;

                    if (byte_idx == 0) begin
                        shift_reg <= reg_rom[15:8];
                        state     <= SEND_BIT;
                    end 
                    else if (byte_idx == 1) begin
                        shift_reg <= reg_rom[7:0];
                        state     <= SEND_BIT;
                    end 
                    else begin
                        state <= STOP;
                    end
                end

                STOP: begin
                    cam_sioc <= 0;
                    siod_reg <= 0;
                    siod_oe  <= 1;
                    state    <= STOP_H;
                end

                STOP_H: begin
                    cam_sioc <= 1;
                    siod_reg <= 1;
                    state    <= NEXT_REG;
                end

                NEXT_REG: begin
                    if (reg_rom == 16'hFFFF) begin
                        config_done <= 1;
                        state       <= DONE;
                    end 
                    else begin
                        reg_idx <= reg_idx + 1;
                        if (reg_idx == 0)
                            delay_cnt <= 24'd50000;
                        else
                            delay_cnt <= 24'd100;
                        state <= INIT_DELAY;
                    end
                end

                DONE: begin
                    cam_sioc <= 1;
                    siod_reg <= 1;
                    siod_oe  <= 1;
                end
            endcase
        end
    end

endmodule