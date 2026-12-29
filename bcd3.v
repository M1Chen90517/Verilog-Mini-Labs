module bcd3(input wire [9:0] value, output reg [11:0] digits,
            output wire overflow);
    integer i,j;
    assign overflow = value > 999;
    always @* begin
        digits = 0;
        for (i=9;i>=0;i=i-1) begin
            for (j=0;j<3;j=j+1)
                if (digits[j*4 +: 4] >= 5)
                    digits[j*4 +: 4] = digits[j*4 +: 4] + 4'd3;
            digits = {digits[10:0],value[i]};
        end
        if (overflow) digits = 12'hfff;
    end
endmodule

module readout(input wire clk,rst_n,advance, input wire [9:0] value,
               output wire [7:0] sel,seg, output wire overflow);
    wire [11:0] digits;
    bcd3 convert(value,digits,overflow);
    scan6 display(clk,rst_n,advance,{12'h123,digits},sel,seg);
endmodule
