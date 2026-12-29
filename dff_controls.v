// Asynchronous clear has priority over synchronous preset.
module dff_controls(input wire clk, rst_n, set_n, d, output reg q);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            q <= 1'b0;
        else
            q <= d | ~set_n;
    end
endmodule
