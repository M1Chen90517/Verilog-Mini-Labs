// Six active-high selects, active-low segments. Rightmost digit first.
module scan6(input wire clk, rst_n, advance, input wire [23:0] digits,
             output wire [7:0] sel, seg);
    reg [2:0] pos;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) pos <= 0;
        else if (advance) pos <= pos==5 ? 0 : pos+1'b1;
    assign sel = 8'h01 << pos;
    wire [3:0] digit = digits[pos*4 +: 4];
    seven_seg decoder(digit,seg);
endmodule
