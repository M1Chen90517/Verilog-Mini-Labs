// 50 MHz input. Match the rising edges of a reset-low 1 kHz square wave.
module fixed6(input wire clk,rst_n, output wire [7:0] sel,seg);
    reg [15:0] phase;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) phase <= 0;
        else phase <= phase==49999 ? 0 : phase+1'b1;
    scan6 display(clk,rst_n,phase==24999,24'h235739,sel,seg);
endmodule
