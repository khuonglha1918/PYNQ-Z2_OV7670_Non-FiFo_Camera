module osd_generator #(parameter H_ACTIVE = 1280)(
    input  wire        pix_clk,
    input  wire        rst,
    input  wire        vde,
    input  wire [10:0] h_cnt,
    input  wire [9:0]  v_cnt,
    input  wire [1:0]  img_mode,
    input  wire [7:0]  fps_value,
    output reg         osd_pixel,
    output reg         osd_region
);

    localparam OSD_CHARS   = 34;
    localparam OSD_W       = OSD_CHARS * 8;
    localparam OSD_H       = 8;
    localparam OSD_Y_OFF   = 20;
    localparam OSD_X_SHIFT = 40;

    wire osd_active = vde &&
        (v_cnt >= OSD_Y_OFF) &&
        (v_cnt <  OSD_Y_OFF + OSD_H) &&
        (h_cnt >= (H_ACTIVE - OSD_W - OSD_X_SHIFT)) &&
        (h_cnt <  (H_ACTIVE - OSD_X_SHIFT));

    wire [8:0] osd_x      = h_cnt - (H_ACTIVE - OSD_W - OSD_X_SHIFT);
    wire [9:0] osd_y_full = v_cnt - OSD_Y_OFF;
    wire [2:0] osd_y      = osd_y_full[2:0];
    wire [5:0] char_index = osd_x[8:3];
    wire [2:0] bit_x      = osd_x[2:0];

    wire [3:0] fps_tens = fps_value / 10;
    wire [3:0] fps_ones = fps_value % 10;

    // Font digit function (0-9)
    function [7:0] font_digit(input [3:0] digit, input [2:0] row);
    begin
        case (digit)
            4'd0: case(row) 
				0: font_digit = 8'b00111100;
				1: font_digit = 8'b01100110;
				2: font_digit = 8'b01101110;
				3: font_digit = 8'b01110110;
				4: font_digit = 8'b01100110;
				5: font_digit = 8'b01100110;
				6: font_digit = 8'b00111100;
				default: font_digit = 8'b00000000;
			endcase
            4'd1: case(row)
				0: font_digit = 8'b00011000;
				1: font_digit = 8'b00111000;
				2: font_digit = 8'b00011000;
				3: font_digit = 8'b00011000;
				4: font_digit = 8'b00011000;
				5: font_digit = 8'b00011000;
				6: font_digit = 8'b00111100;
				default: font_digit = 8'b00000000;
			endcase
            4'd2: case(row)
				0: font_digit = 8'b00111100;
				1: font_digit = 8'b01100110;
				2: font_digit = 8'b00000110;
				3: font_digit = 8'b00011100;
				4: font_digit = 8'b00110000;
				5: font_digit = 8'b01100000;
				6: font_digit = 8'b01111110;
				default: font_digit = 8'b00000000;
			endcase
            4'd3: case(row)
				0: font_digit = 8'b00111100;
				1: font_digit = 8'b01100110;
				2: font_digit = 8'b00000110;
				3: font_digit = 8'b00011100;
				4: font_digit = 8'b00000110;
				5: font_digit = 8'b01100110;
				6: font_digit = 8'b00111100;
				default: font_digit = 8'b00000000;
			endcase
            4'd4: case(row)
				0: font_digit = 8'b00001100;
				1: font_digit = 8'b00011100;
				2: font_digit = 8'b00101100;
				3: font_digit = 8'b01001100;
				4: font_digit = 8'b01111110;
				5: font_digit = 8'b00001100;
				6: font_digit = 8'b00001100;
				default: font_digit = 8'b00000000;
			endcase
            4'd5: case(row)
				0: font_digit = 8'b01111110;
				1: font_digit = 8'b01100000;
				2: font_digit = 8'b01111100;
				3: font_digit = 8'b00000110;
				4: font_digit = 8'b00000110;
				5: font_digit = 8'b01100110;
				6: font_digit = 8'b00111100;
				default: font_digit = 8'b00000000;
			endcase
            4'd6: case(row)
				0: font_digit = 8'b00111100;
				1: font_digit = 8'b01100110;
				2: font_digit = 8'b01100000;
				3: font_digit = 8'b01111100;
				4: font_digit = 8'b01100110;
				5: font_digit = 8'b01100110;
				6: font_digit = 8'b00111100;
				default: font_digit = 8'b00000000;
			endcase
            4'd7: case(row)
				0: font_digit = 8'b01111110;
				1: font_digit = 8'b00000110;
				2: font_digit = 8'b00001100;
				3: font_digit = 8'b00011000;
				4: font_digit = 8'b00110000;
				5: font_digit = 8'b00110000;
				6: font_digit = 8'b00110000;
				default: font_digit = 8'b00000000;
			endcase
            4'd8: case(row)
				0: font_digit = 8'b00111100;
				1: font_digit = 8'b01100110;
				2: font_digit = 8'b01100110;
				3: font_digit = 8'b00111100;
				4: font_digit = 8'b01100110;
				5: font_digit = 8'b01100110;
				6: font_digit = 8'b00111100;
				default: font_digit = 8'b00000000;
			endcase
            4'd9: case(row)
				0: font_digit = 8'b00111100;
				1: font_digit = 8'b01100110;
				2: font_digit = 8'b01100110;
				3: font_digit = 8'b00111110;
				4: font_digit = 8'b00000110;
				5: font_digit = 8'b01100110;
				6: font_digit = 8'b00111100;
				default: font_digit = 8'b00000000;
			endcase
            default: font_digit = 8'b00000000;
        endcase
    end
    endfunction

    // Font character function (letters)
    function [7:0] font_char(input [4:0] ch, input [2:0] row);
    begin
        case (ch)
            5'd0: case(row)	// T
				0: font_char = 8'b01111110;
				1: font_char = 8'b00011000;
				2: font_char = 8'b00011000;
				3: font_char = 8'b00011000;
				4: font_char = 8'b00011000;
				5: font_char = 8'b00011000;
				6: font_char = 8'b00011000;
				default: font_char = 8'b00000000;
			endcase
            5'd1: case(row) // E
				0: font_char = 8'b01111110;
				1: font_char = 8'b01100000;
				2: font_char = 8'b01100000;
				3: font_char = 8'b01111100;
				4: font_char = 8'b01100000;
				5: font_char = 8'b01100000;
				6: font_char = 8'b01111110;
				default: font_char = 8'b00000000;
			endcase
            5'd2: case(row) // A
				0: font_char = 8'b00111100;
				1: font_char = 8'b01100110;
				2: font_char = 8'b01100110;
				3: font_char = 8'b01111110;
				4: font_char = 8'b01100110;
				5: font_char = 8'b01100110;
				6: font_char = 8'b01100110;
				default: font_char = 8'b00000000;
			endcase
            5'd3: case(row) // M
				0: font_char = 8'b01100110;
				1: font_char = 8'b01111110;
				2: font_char = 8'b01111110;
				3: font_char = 8'b01001010;
				4: font_char = 8'b01100110;
				5: font_char = 8'b01100110;
				6: font_char = 8'b01100110;
				default: font_char = 8'b00000000;
			endcase
            5'd4: font_char = 8'b00000000; // space
            5'd5: case(row) // |
				0: font_char = 8'b00011000;
				1: font_char = 8'b00011000;
				2: font_char = 8'b00011000;
				3: font_char = 8'b00011000;
				4: font_char = 8'b00011000;
				5: font_char = 8'b00011000;
				6: font_char = 8'b00011000;
				default: font_char = 8'b00000000;
			endcase
            5'd6: case(row) // F
				0: font_char = 8'b01111110;
				1: font_char = 8'b01100000;
				2: font_char = 8'b01100000;
				3: font_char = 8'b01111100;
				4: font_char = 8'b01100000;
				5: font_char = 8'b01100000;
				6: font_char = 8'b01100000;
				default: font_char = 8'b00000000;
			endcase
            5'd7: case(row) // P
				0: font_char = 8'b01111100;
				1: font_char = 8'b01100110;
				2: font_char = 8'b01100110;
				3: font_char = 8'b01111100;
				4: font_char = 8'b01100000;
				5: font_char = 8'b01100000;
				6: font_char = 8'b01100000;
				default: font_char = 8'b00000000;
			endcase
            5'd8: case(row) // S
				0: font_char = 8'b00111110;
				1: font_char = 8'b01100000;
				2: font_char = 8'b01100000;
				3: font_char = 8'b00111100;
				4: font_char = 8'b00000110;
				5: font_char = 8'b00000110;
				6: font_char = 8'b01111100;
				default: font_char = 8'b00000000;
			endcase
            5'd9: case(row) // :
				0: font_char = 8'b00000000;
				1: font_char = 8'b00011000;
				2: font_char = 8'b00011000;
				3: font_char = 8'b00000000;
				4: font_char = 8'b00011000;
				5: font_char = 8'b00011000;
				6: font_char = 8'b00000000;
				default: font_char = 8'b00000000;
			endcase
            5'd10: case(row) // I
				0: font_char = 8'b00111100;
				1: font_char = 8'b00011000;
				2: font_char = 8'b00011000;
				3: font_char = 8'b00011000;
				4: font_char = 8'b00011000;
				5: font_char = 8'b00011000;
				6: font_char = 8'b00111100;
				default: font_char = 8'b00000000;
			endcase
            5'd11: case(row) // N
				0: font_char = 8'b01100010;
				1: font_char = 8'b01110010;
				2: font_char = 8'b01111010;
				3: font_char = 8'b01101110;
				4: font_char = 8'b01100110;
				5: font_char = 8'b01100110;
				6: font_char = 8'b01100110;
				default: font_char = 8'b00000000;
			endcase
            5'd12: case(row) // G
				0: font_char = 8'b00111100;
				1: font_char = 8'b01100110;
				2: font_char = 8'b01100000;
				3: font_char = 8'b01101110;
				4: font_char = 8'b01100110;
				5: font_char = 8'b01100110;
				6: font_char = 8'b00111110;
				default: font_char = 8'b00000000;
			endcase
            5'd13: case(row) // R
				0: font_char = 8'b01111100;
				1: font_char = 8'b01100110;
				2: font_char = 8'b01100110;
				3: font_char = 8'b01111100;
				4: font_char = 8'b01101100;
				5: font_char = 8'b01100110;
				6: font_char = 8'b01100110;
				default: font_char = 8'b00000000;
			endcase
            5'd14: case(row) // Y
				0: font_char = 8'b01100110;
				1: font_char = 8'b01100110;
				2: font_char = 8'b00111100;
				3: font_char = 8'b00011000;
				4: font_char = 8'b00011000;
				5: font_char = 8'b00011000;
				6: font_char = 8'b00011000;
				default: font_char = 8'b00000000;
			endcase
            5'd15: case(row) // D
				0: font_char = 8'b01111100;
				1: font_char = 8'b01100110;
				2: font_char = 8'b01100110;
				3: font_char = 8'b01100110;
				4: font_char = 8'b01100110;
				5: font_char = 8'b01100110;
				6: font_char = 8'b01111100;
				default: font_char = 8'b00000000;
			endcase
            5'd16: case(row) // U
				0: font_char = 8'b01100110;
				1: font_char = 8'b01100110;
				2: font_char = 8'b01100110;
				3: font_char = 8'b01100110;
				4: font_char = 8'b01100110;
				5: font_char = 8'b01111110;
				6: font_char = 8'b00111100;
				default: font_char = 8'b00000000;
			endcase
            5'd17: case(row) // V
				0: font_char = 8'b01000010;
				1: font_char = 8'b01000010;
				2: font_char = 8'b01100110;
				3: font_char = 8'b00100100;
				4: font_char = 8'b00100100;
				5: font_char = 8'b00011000;
				6: font_char = 8'b00011000;
				default: font_char = 8'b00000000;
			endcase
            5'd18: case(row) // .
				0: font_char = 8'b00000000;
				1: font_char = 8'b00000000;
				2: font_char = 8'b00000000;
				3: font_char = 8'b00000000;
				4: font_char = 8'b00000000;
				5: font_char = 8'b00011000;
				6: font_char = 8'b00011000;
				default: font_char = 8'b00000000;
			endcase
            default: font_char = 8'b00000000;
        endcase
    end
    endfunction

    // Static character mapping
    reg [4:0] char_id_static;
    always @(*) begin
        case (char_index)
            6'd0:  char_id_static = 5'd0;   // T
            6'd1:  char_id_static = 5'd1;   // E
            6'd2:  char_id_static = 5'd2;   // A
            6'd3:  char_id_static = 5'd3;   // M
            6'd4:  char_id_static = 5'd4;   // space
            6'd6:  char_id_static = 5'd9;   // :
            6'd7:  char_id_static = 5'd4;   // space
            6'd8:  char_id_static = 5'd15;  // D
            6'd9:  char_id_static = 5'd10;  // I
            6'd10: char_id_static = 5'd1;   // E
            6'd11: char_id_static = 5'd11;  // N
            6'd12: char_id_static = 5'd0;   // T
            6'd13: char_id_static = 5'd16;  // U
            6'd14: char_id_static = 5'd18;  // .
            6'd15: char_id_static = 5'd17;  // V
            6'd16: char_id_static = 5'd11;  // N
            6'd17: char_id_static = 5'd4;   // space
            6'd18: char_id_static = 5'd5;   // |
            6'd19: char_id_static = 5'd4;   // space
            6'd24: char_id_static = 5'd4;   // space
            6'd25: char_id_static = 5'd5;   // |
            6'd26: char_id_static = 5'd4;   // space
            6'd27: char_id_static = 5'd6;   // F
            6'd28: char_id_static = 5'd7;   // P
            6'd29: char_id_static = 5'd8;   // S
            6'd30: char_id_static = 5'd9;   // :
            6'd31: char_id_static = 5'd4;   // space
            default: char_id_static = 5'd4; // space
        endcase
    end

    // Mode label characters
    reg [3:0] mode_char0, mode_char1, mode_char2, mode_char3;
    always @(*) begin
        case (img_mode)
            2'd0: begin						// TINT color
				mode_char0 = 4'd0;
				mode_char1 = 4'd10;
				mode_char2 = 4'd11;
				mode_char3 = 4'd0;
			end
            2'd1: begin						// GRAY color
				mode_char0 = 4'd12;
				mode_char1 = 4'd13;
				mode_char2 = 4'd2;
				mode_char3 = 4'd14;
			end
            2'd2: begin						// EDGE detect
				mode_char0 = 4'd1;
				mode_char1 = 4'd15;
				mode_char2 = 4'd12;
				mode_char3 = 4'd1;
			end
            default: begin
				mode_char0 = 4'd0;
				mode_char1 = 4'd10;
				mode_char2 = 4'd11;
				mode_char3 = 4'd0;
			end
        endcase
    end

    // Build row bits
    wire [7:0] row_bits =
        (char_index == 6'd5)  ? font_digit(4'd2, osd_y) :
        (char_index == 6'd20) ? font_char(mode_char0, osd_y) :
        (char_index == 6'd21) ? font_char(mode_char1, osd_y) :
        (char_index == 6'd22) ? font_char(mode_char2, osd_y) :
        (char_index == 6'd23) ? font_char(mode_char3, osd_y) :
        (char_index == 6'd32) ? font_digit(fps_tens, osd_y) :
        (char_index == 6'd33) ? font_digit(fps_ones, osd_y) :
                                font_char(char_id_static, osd_y);

    wire pixel_on = row_bits[7-bit_x];

    always @(posedge pix_clk or posedge rst) begin
        if (rst) begin
            osd_region <= 0;
            osd_pixel  <= 0;
        end else begin
            osd_region <= osd_active;
            osd_pixel  <= pixel_on;
        end
    end

endmodule