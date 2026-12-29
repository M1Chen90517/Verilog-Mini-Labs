// Positive half periods in input clocks. Pulses coincide with rising edges.
module clock6 #(parameter integer SECOND_HALF=25000000, SCAN_HALF=25000)
    (input wire clk,rst_n, output wire [5:0] scan,
     output wire [1:0] scan_n, output wire [7:0] seg);
    reg [31:0] a,b;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            a <= 0;
            b <= 0;
        end else begin
            a <= a==2*SECOND_HALF-1 ? 0 : a+1'b1;
            b <= b==2*SCAN_HALF-1 ? 0 : b+1'b1;
        end
    wire [4:0] h;
    wire [5:0] m,s;
    time24 timer(clk,rst_n,a==SECOND_HALF-1,h,m,s);
    function [7:0] pack2(input [5:0] value);
        begin
            pack2[7:4]=value/10;
            pack2[3:0]=value%10;
        end
    endfunction
    scan6 display(clk,rst_n,b==SCAN_HALF-1,
                  {pack2({1'b0,h}),pack2(m),pack2(s)},{scan_n,scan},seg);
endmodule
