module timing_generator #(
    parameter H_ACTIVE = 1280,
    parameter H_FP     = 110,
    parameter H_SYNC   = 40,
    parameter H_BP     = 220,
    parameter H_TOTAL  = 1650,
    parameter V_ACTIVE = 720,
    parameter V_FP     = 5,
    parameter V_SYNC   = 5,
    parameter V_BP     = 20,
    parameter V_TOTAL  = 750
)(
    input  wire       pix_clk,
    input  wire       rst,
    output reg [10:0] h_cnt,
    output reg [9:0]  v_cnt,
    output reg        hsync,
    output reg        vsync,
    output reg        vde
);

    always @(posedge pix_clk or posedge rst) begin
        if (rst) begin
            h_cnt <= 0;
            v_cnt <= 0;
        end else begin
            if (h_cnt == H_TOTAL - 1) begin
                h_cnt <= 0;
                if (v_cnt == V_TOTAL - 1)
                    v_cnt <= 0;
                else
                    v_cnt <= v_cnt + 1;
            end else begin
                h_cnt <= h_cnt + 1;
            end
        end
    end

    always @(posedge pix_clk or posedge rst) begin
        if (rst) begin
            hsync <= 1;
            vsync <= 1;
            vde   <= 0;
        end else begin
            hsync <= ~((h_cnt >= H_ACTIVE + H_FP) &&
                       (h_cnt <  H_ACTIVE + H_FP + H_SYNC));
            vsync <= ~((v_cnt >= V_ACTIVE + V_FP) &&
                       (v_cnt <  V_ACTIVE + V_FP + V_SYNC));
            vde   <= (h_cnt < H_ACTIVE) && (v_cnt < V_ACTIVE);
        end
    end

endmodule