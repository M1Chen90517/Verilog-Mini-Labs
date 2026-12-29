module fanout(input wire sw, output wire [11:0] led);
    assign led = {12{sw}};
endmodule
