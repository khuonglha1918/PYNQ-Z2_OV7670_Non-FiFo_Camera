module button_debouncer(
    input  wire clk,
    input  wire rst,
    input  wire btn,
    output reg  btn_falling_edge
);

    reg btn_meta, btn_sync, btn_prev;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            btn_meta <= 0;
            btn_sync <= 0;
            btn_prev <= 0;
            btn_falling_edge <= 0;
        end else begin
            btn_meta <= btn;
            btn_sync <= btn_meta;
            btn_prev <= btn_sync;
            btn_falling_edge <= btn_prev && !btn_sync;
        end
    end

endmodule