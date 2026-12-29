`timescale 1ns/1ps
module tb_clock6;
    reg clk=0,rst_n=1;
    wire [7:0] sel,seg,ps,pg;
    clock6 #(7,1) demo(clk,rst_n,sel[5:0],sel[7:6],seg);
    clock6 board(clk,rst_n,ps[5:0],ps[7:6],pg);
    always #10 clk=~clk;
    integer i,t,p,d;
    reg [79:0] lut;
    initial begin
        lut=80'h9080f8829299b0a4f9c0;
        $dumpfile("clock6.vcd"); $dumpvars(0,sel,seg,ps,pg,rst_n);
        #2 rst_n=0; #1;
        if({ps,pg,sel,seg}!==32'h01f801f8) $fatal(1,"[TB_ERROR] reset");
        @(negedge clk); rst_n=1;
        board.a=24999998;
        board.b=24997;
        for(i=1;i<=30000;i=i+1) begin
            @(posedge clk); #1;
            t=41197+(i+7)/14;
            p=((i+1)/2)%6;
            d=(t/(p<2 ? 1 : p<4 ? 60 : 3600))%60;
            d=p%2 ? d/10 : d%10;
            if(sel!==(1<<p) || seg!==lut[8*d +: 8])
                $fatal(1,"[TB_ERROR] cycle %d digit %d sel=%h seg=%h",i,d,sel,seg);
            if({ps,pg}!==(i==1 ? 16'h01f8 : i==2 ? 16'h0180 : 16'h02b0))
                $fatal(1,"[TB_ERROR] board boundary %d",i);
        end
        #1 rst_n=0; #1;
        if({ps,pg,sel,seg}!==32'h01f801f8) $fatal(1,"[TB_ERROR] restart");
        $display("PASS 30000 cycles, 15000 slots, default boundaries");
        $display("[TB_INFO] Simulation Finished!"); $finish;
    end
endmodule
