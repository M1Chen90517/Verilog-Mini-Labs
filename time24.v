// tick is a synchronous one-cycle enable.
module time24(input wire clk, rst_n, tick,
              output reg [4:0] hour, output reg [5:0] minute, second);
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            hour <= 11;
            minute <= 26;
            second <= 37;
        end else if (tick) begin
            if (second != 59) second <= second+1'b1;
            else begin
                second <= 0;
                if (minute != 59) minute <= minute+1'b1;
                else begin
                    minute <= 0;
                    hour <= hour==23 ? 0 : hour+1'b1;
                end
            end
        end
endmodule
