`timescale 1ns/1ps
module tb_display_demo;
    reg clk=0,rst_n=1;
    wire fast,slow;
    wire [7:0] sf,ss,fixed_seg,seg;
    display_demo #(1,25000) fixed_mode(clk,rst_n,fast,sf,fixed_seg);
    display_demo #(0,3) live_mode(clk,rst_n,slow,ss,seg);
    reg [7:0] codes[0:10];
    integer i;
    always #10 clk=~clk;
    initial begin
        $dumpfile("display_demo.vcd"); $dumpvars(1,tb_display_demo);
        {codes[0],codes[1],codes[2],codes[3],codes[4],codes[5],
         codes[6],codes[7],codes[8],codes[9],codes[10]}=88'hc0f9a4b0999282f88090ff;
        #1 rst_n=0; #2;
        if({fast,slow,seg}!==10'h0c0) $fatal(1,"[TB_ERROR] reset");
        @(negedge clk); rst_n=1;
        for(i=1;i<=50001;i=i+1) begin
            @(posedge clk); #1;
            if(fast!==((i/25000)%2) || slow!==((i/3)%2)
               || {sf,ss,fixed_seg}!==24'hffff82 || seg!==codes[((i+3)/6)%11])
                $fatal(1,"[TB_ERROR] cycle %d fast=%b slow=%b seg=%h",i,fast,slow,seg);
        end
        $display("PASS 50001 cycles, 1 kHz, fixed six and 0-10 blank loop");
        $display("[TB_INFO] Simulation Finished!"); $finish;
    end
endmodule
