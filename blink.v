module blink #(parameter integer HALF_TICKS=50000000)
    (input wire clk, input wire rst_n, output reg led);
    // HALF_TICKS must be positive.
    reg [31:0] count;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 0;
            led <= 0;
        end else if (count == HALF_TICKS-1) begin
            count <= 0;
            led <= ~led;
        end else count <= count + 1'b1;
    end
endmodule
