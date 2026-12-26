`timescale 1ns/1ps
`default_nettype none
// Independent combinational exercises. All inputs active high.
module nand2(input wire a,b, output wire y);
    assign y = ~(a & b);
endmodule

module xor2(input wire a,b, output wire y);
    assign y = a ^ b;
endmodule

module half_adder(input wire a,b, output wire sum,carry);
    xor2 u_sum(.a(a), .b(b), .y(sum));
    assign carry = a & b;
endmodule

// External cycle count. Equality is a level sampled on each rising edge.
module shift12(input wire clk,rst_n, input wire [25:0] cnt,
               output reg [11:0] led);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            led <= 12'h001;
        else if (cnt == 26'd49999999)
            led <= {led[10:0], led[11]};
    end
endmodule

// Preserve the original blank cycle after digit 9.
module count11(input wire clk,rst_n, output reg [3:0] digit);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            digit <= 4'd0;
        else if (digit <= 4'd9)
            digit <= digit + 4'd1;
        else
            digit <= 4'd0;
    end
endmodule

// Active low {dp,g,f,e,d,c,b,a}. No decimal point.
module seven_seg(input wire [3:0] digit, output reg [7:0] seg);
    always @* begin
        case (digit)
            4'd0: seg = 8'hc0;
            4'd1: seg = 8'hf9;
            4'd2: seg = 8'ha4;
            4'd3: seg = 8'hb0;
            4'd4: seg = 8'h99;
            4'd5: seg = 8'h92;
            4'd6: seg = 8'h82;
            4'd7: seg = 8'hf8;
            4'd8: seg = 8'h80;
            4'd9: seg = 8'h90;
            default: seg = 8'hff;
        endcase
    end
endmodule
`default_nettype wire
