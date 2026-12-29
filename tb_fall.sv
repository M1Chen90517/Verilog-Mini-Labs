`timescale 1ns/1ps
module tb_fall;
    reg clk=0, din=0;
    wire pulse;
    fall dut(clk,din,pulse);
    always #5 clk=~clk;
    integer wordno, bitno, checks=0, pulses=0;
    reg expected, prior;
    initial begin
        $dumpfile("fall.vcd"); $dumpvars(0,tb_fall);
        @(posedge clk); #1;
        if(pulse !== 1'bx) $fatal(1,"[TB_ERROR] first sample must be X for din=0");
        prior=0;
        for(wordno=0;wordno<256;wordno=wordno+1)
            for(bitno=7;bitno>=0;bitno=bitno-1) begin
                @(negedge clk); din=wordno[bitno];
                expected=(prior==1 && din==0);
                @(posedge clk); #1;
                if(pulse !== expected)
                    $fatal(1,"[TB_ERROR] step %d din=%b expected=%b got=%b",checks,din,expected,pulse);
                prior=din; checks=checks+1; pulses=pulses+pulse;
            end
        $display("PASS %d comparisons, %d pulses",checks,pulses);
        $display("[TB_INFO] Simulation Finished!"); $finish;
    end
endmodule
