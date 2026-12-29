`timescale 1ns/1ps
module tb_fixed6;
    reg clk=0,rst_n=1;
    wire [7:0] sel,seg;
    fixed6 dut(clk,rst_n,sel,seg);
    always #10 clk=~clk;
    integer i,p;
    reg [47:0] codes=48'ha4b092f8b090;
    initial begin
        $dumpfile("fixed6.vcd"); $dumpvars(0,sel,seg,rst_n);
        #2 rst_n=0; #1;
        if(sel!==1 || seg!==8'h90) $fatal(1,"[TB_ERROR] reset");
        @(negedge clk); rst_n=1;
        for(i=1;i<=600000;i=i+1) begin
            @(posedge clk); #1;
            p=((i+25000)/50000)%6;
            if(sel!==(1<<p) || seg!==codes[p*8 +: 8])
                $fatal(1,"[TB_ERROR] cycle %d want pos %d got %h %h",i,p,sel,seg);
        end
        $display("PASS 600000 cycles, 12 advances");
        $display("[TB_INFO] Simulation Finished!"); $finish;
    end
endmodule
