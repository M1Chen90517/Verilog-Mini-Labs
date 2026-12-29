`timescale 1ns/1ps
module tb_mux_lab;
    reg [1:0] pair,sel;
    reg s;
    reg [3:0] p;
    wire f2,f4;
    mux2_gate base(pair[0],pair[1],s,f2);
    mux4_tree tree(p,sel,f4);
    integer i,j;
    initial begin
        $dumpfile("mux_lab.vcd"); $dumpvars(0,tb_mux_lab);
        p=0; sel=0;
        // Hold the data constant while switching the selected input.
        for(i=0;i<4;i=i+1) begin
            pair=i;
            for(j=0;j<2;j=j+1) begin
                s=j; #10;
                if(f2!==pair[s])
                    $fatal(1,"[TB_ERROR] pair=%b s=%b expected=%b got=%b",pair,s,pair[s],f2);
            end
        end
        for(i=0;i<16;i=i+1) begin
            p=i;
            for(j=0;j<4;j=j+1) begin
                sel=j; #10;
                if(f4!==p[sel])
                    $fatal(1,"[TB_ERROR] p=%b sel=%b expected=%b got=%b",p,sel,p[sel],f4);
            end
        end
        $display("PASS mux2=8 mux4=64");
        $display("[TB_INFO] Simulation Finished!"); $finish;
    end
endmodule
