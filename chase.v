// One clock domain. STEP is the number of input cycles per position.
module chase #(parameter integer STEP=25000000)
    (input wire clk, input wire rst_n, output reg [11:0] led);
    reg [31:0] count;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            led <= 12'h001;
            count <= 0;
        end else if (count == STEP-1) begin
            led <= {led[10:0],led[11]};
            count <= 0;
        end else count <= count + 1'b1;
    end
endmodule

module chase_pair(input wire clk, input wire rst_n,
                  output wire [11:0] fast, slow);
    chase fast_lane(clk,rst_n,fast);
    chase #(50000000) slow_lane(clk,rst_n,slow);
endmodule
