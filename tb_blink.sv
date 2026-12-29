`timescale 1ns/1ps
module tb_blink;
    reg clk=0, rst_n=1;
    wire a,b,c,d;
    blink #(1) one(clk,rst_n,a);
    blink #(3) three(clk,rst_n,b);
    blink #(8) eight(clk,rst_n,c);
    blink normal(clk,rst_n,d);
    always #10 clk=~clk;
    integer i,round;
    initial begin
        $dumpfile("blink.vcd"); $dumpvars(0,tb_blink);
        for(round=0;round<2;round=round+1) begin
            #2 rst_n=0; #1;
            if({a,b,c,d}!==4'b0 || normal.count!==0)
                $fatal(1,"[TB_ERROR] async reset");
            @(negedge clk); rst_n=1;
            normal.count=49999998; // skip the long prefix
            for(i=1;i<=29;i=i+1) begin
                @(posedge clk); #1;
                if(a!==(i%2) || b!==((i/3)%2) || c!==((i/8)%2)
                   || d!==(i>=2) || normal.count!==(i==1 ? 49999999 : i-2))
                    $fatal(1,"[TB_ERROR] round=%d cycle=%d",round,i);
            end
        end
        $display("PASS 58 cycles, four dividers, asynchronous reset");
        $display("[TB_INFO] Simulation Finished!"); $finish;
    end
endmodule
