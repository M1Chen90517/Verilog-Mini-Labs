`timescale 1ns/1ps
module tb_scan6;
    reg clk=0,rst_n=1,en=0;
    reg [23:0] digits=0;
    wire [7:0] sel,seg;
    scan6 dut(clk,rst_n,en,digits,sel,seg);
    always #10 clk=~clk;
    integer i,p;
    reg [7:0] refcode[0:15];
    initial begin
        $dumpfile("scan6.vcd"); $dumpvars(0,tb_scan6);
        {refcode[0],refcode[1],refcode[2],refcode[3],refcode[4],refcode[5],
         refcode[6],refcode[7],refcode[8],refcode[9]}=80'hc0f9a4b0999282f88090;
        for(i=10;i<16;i=i+1) refcode[i]=8'hff;
        #2 rst_n=0; #1;
        if(sel!==1 || seg!==8'hc0) $fatal(1,"[TB_ERROR] reset");
        @(negedge clk); rst_n=1;
        for(i=0;i<16;i=i+1) for(p=0;p<6;p=p+1) begin
            digits=24'hffffff;
            digits[p*4 +: 4]=i;
            en=0; @(posedge clk); #1;
            if(sel!==(1<<p) || seg!==refcode[i])
                $fatal(1,"[TB_ERROR] pos=%d digit=%d sel=%h seg=%h",p,i,sel,seg);
            @(negedge clk); en=1; @(posedge clk); #1;
            if(sel!==(1<<((p+1)%6))) $fatal(1,"[TB_ERROR] advance %d",p);
            @(negedge clk);
        end
        $display("PASS 96 digit checks and 96 advances");
        $display("[TB_INFO] Simulation Finished!"); $finish;
    end
endmodule
