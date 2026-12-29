`timescale 1ns/1ps
module tb_chase;
    reg clk=0, rst_n=1;
    wire [11:0] a,b,f,s;
    chase #(3) x(clk,rst_n,a);
    chase #(6) y(clk,rst_n,b);
    chase_pair pair(clk,rst_n,f,s);
    always #10 clk=~clk;
    integer i;
    initial begin
        $dumpfile("chase.vcd"); $dumpvars(0,tb_chase);
        #2 rst_n=0; #1;
        if ({a,b,f,s}!=={4{12'h001}}) $fatal(1,"[TB_ERROR] initial reset");
        @(negedge clk); rst_n=1;
        pair.fast_lane.count=24999998;
        pair.slow_lane.count=49999997;
        for(i=1;i<=77;i=i+1) begin
            @(posedge clk); #1;
            if(a!==(12'h001<<((i/3)%12)) || b!==(12'h001<<((i/6)%12))
                || f!==(i<2?1:2) || s!==(i<3?1:2))
                $fatal(1,"[TB_ERROR] cycle %d got %h %h %h %h",i,a,b,f,s);
        end
        #2 rst_n=0; #1;
        if ({a,b,f,s}!=={4{12'h001}} || x.count!==0 || y.count!==0)
            $fatal(1,"[TB_ERROR] restart");
        $display("PASS 77 cycles, 2 fast laps, 1 slow lap, both thresholds");
        $display("[TB_INFO] Simulation Finished!"); $finish;
    end
endmodule
