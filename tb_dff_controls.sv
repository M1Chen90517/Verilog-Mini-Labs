`timescale 1ns/1ps
module tb_dff_controls;
    reg clk=0, rst_n=1, set_n=1, d=0;
    wire q;
    dff_controls dut(clk,rst_n,set_n,d,q);
    always #5 clk=~clk;
    integer n,checks=0;
    task verify(input bit want);
        begin
            if (q !== want)
                $fatal(1,"[TB_ERROR] check=%d t=%t rst_n=%b set_n=%b d=%b expected=%b got=%b",
                       checks,$time,rst_n,set_n,d,want,q);
            checks=checks+1;
        end
    endtask
    initial begin
        $dumpfile("dff_controls.vcd"); $dumpvars(0,clk,rst_n,set_n,d,q);
        #1 rst_n=0; #1; verify(0);
        // A preset pulse entirely between two rising edges is ignored.
        @(negedge clk); rst_n=1; set_n=0; #1; verify(0);
        #1 set_n=1; @(posedge clk); #1; verify(0);
        @(negedge clk); d=1; @(posedge clk); #1; verify(1);
        // A clear pulse between rising edges takes effect immediately.
        #1 rst_n=0; #1; verify(0);
        #1 rst_n=1; #1; verify(0);
        @(posedge clk); #1; verify(1);
        // Establish both prior states for every input combination.
        for(n=0;n<16;n=n+1) begin
            @(negedge clk); rst_n=1; set_n=1; d=n[3];
            @(posedge clk); #1; verify(n[3]);
            @(negedge clk); {rst_n,set_n,d}=n[2:0];
            #1; verify(n[2] ? n[3] : 1'b0);
            @(posedge clk); #1;
            if (!rst_n) verify(0);
            else if (!set_n) verify(1);
            else verify(d);
        end
        $display("PASS %d checks, 16 state/input combinations and narrow pulses",checks);
        $display("[TB_INFO] Simulation Finished!"); $finish;
    end
endmodule
