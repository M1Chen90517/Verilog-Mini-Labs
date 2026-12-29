module fall(input wire clk, input wire din, output wire dout);
    // No reset: two samples are needed to establish both registers.
    reg [1:0] history;
    always @(posedge clk)
        history <= {history[0], din};
    assign dout = history[1] & ~history[0];
endmodule
