// Compare one-based slots and elapsed time. One input edge per step.
module limit60(input wire clk,rst_n, output reg [5:0] minute,second,
               output wire [5:0] elapsed_min,elapsed_sec);
    always @(posedge clk or negedge rst_n)
        if(!rst_n) begin
            minute <= 0;
            second <= 1;
        end else if(minute==60) second <= 0;
        else if(second==60) begin
            minute <= minute+1'b1;
            second <= 1;
        end else second <= second+1'b1;
    assign elapsed_min = minute;
    assign elapsed_sec = minute==60 ? 0 : second-1'b1;
endmodule
