`timescale 1ns/1ps
module tb_limit60;
    reg clk=0,rst_n=1;
    wire [5:0] m,s,em,es;
    limit60 dut(clk,rst_n,m,s,em,es);
    always #5 clk=~clk;
    integer i,n;
    initial begin
        $dumpfile("limit60.vcd"); $dumpvars(0,tb_limit60);
        #1 rst_n=0; #1;
        if({m,s,em,es}!==24'h001000) $fatal(1,"[TB_ERROR] reset");
        @(negedge clk); rst_n=1;
        for(i=1;i<=3610;i=i+1) begin
            @(posedge clk); #1;
            n=i>3600 ? 3600 : i;
            if(m!==n/60 || s!==(i>3600 ? 0 : i%60+1) || em!==n/60 || es!==n%60)
                $fatal(1,"[TB_ERROR] step %d slot %d:%d elapsed %d:%d",i,m,s,em,es);
        end
        $display("PASS 3610 ticks including saturation");
        $display("[TB_INFO] Simulation Finished!"); $finish;
    end
endmodule
