`timescale 1ns/1ps
module tb_time24;
    reg clk=0,rst_n=1,tick=0;
    wire [4:0] h;
    wire [5:0] m,s;
    time24 dut(clk,rst_n,tick,h,m,s);
    always #5 clk=~clk;
    integer i,t;
    task check_time(input integer refsec);
        begin
            if(h!==refsec/3600 || m!==(refsec/60)%60 || s!==refsec%60)
                $fatal(1,"[TB_ERROR] second %d got %d:%d:%d",refsec,h,m,s);
        end
    endtask
    initial begin
        $dumpfile("time24.vcd"); $dumpvars(0,h,m,s,tick,rst_n);
        #2 rst_n=0; #1; check_time(41197);
        @(negedge clk); rst_n=1;
        for(i=0;i<=86400;i=i+1) begin
            t=(41197+i)%86400;
            tick=0; @(posedge clk); #1; check_time(t);
            @(negedge clk); tick=1; @(posedge clk); #1; check_time((t+1)%86400);
            @(negedge clk);
        end
        #1 rst_n=0; #1; check_time(41197);
        $display("PASS 86401 advances, 86401 holds and two resets");
        $display("[TB_INFO] Simulation Finished!"); $finish;
    end
endmodule
