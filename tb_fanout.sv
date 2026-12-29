`timescale 1ns/1ps
module tb_fanout;
    reg sw;
    wire [11:0] led;
    fanout dut(sw,led);
    integer i;
    initial begin
        $dumpfile("fanout.vcd"); $dumpvars(0,tb_fanout);
        for(i=0;i<5;i=i+1) begin
            sw=i[0]; #1;
            if(led !== (sw ? 12'hfff : 12'h000))
                $fatal(1,"[TB_ERROR] sw=%b led=%b",sw,led);
        end
        $display("PASS 5 samples across 12 outputs");
        $display("[TB_INFO] Simulation Finished!"); $finish;
    end
endmodule
