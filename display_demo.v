// FIXED=1 preserves the constant segment pattern from the exercise.
module display_demo #(parameter FIXED=1, parameter integer HALF=25000000)
    (input wire clk, rst_n, output wire wave, output wire [7:0] sel, seg);
    wire [3:0] digit;
    wire [7:0] decoded;
    blink #(HALF) divider(clk,rst_n,wave);
    count11 counter(wave,rst_n,digit);
    seven_seg decoder(digit,decoded);
    assign sel=8'hff;
    assign seg=FIXED ? 8'h82 : decoded;
endmodule
