`timescale 1ns/1ps
module tb_bcd3;
    reg clk=0,rst_n=1;
    reg [9:0] value=0;
    wire [7:0] sel,seg;
    wire overflow;
    readout dut(clk,rst_n,1'b1,value,sel,seg,overflow);
    integer i,p;
    reg [11:0] expected;
    reg [47:0] codes;
    initial begin
        $dumpfile("bcd3.vcd"); $dumpvars(1,tb_bcd3);
        #1 rst_n=0; #1 rst_n=1;
        for(i=0;i<1024;i=i+1) begin
            value=i; #1;
            expected[11:8]=i/100;
            expected[7:4]=(i/10)%10;
            expected[3:0]=i%10;
            if(i>999) expected=12'hfff;
            if(overflow!==(i>999) || dut.digits!==expected)
                $fatal(1,"[TB_ERROR] input %d expected %h got %h",i,expected,dut.digits);
        end
        for(i=0;i<2;i=i+1) begin
            value=i ? 1000 : 185;
            codes=i ? 48'hf9a4b0ffffff : 48'hf9a4b0f98092;
            for(p=0;p<6;p=p+1) begin
                #1;
                if(sel!==(1<<p) || seg!==codes[p*8 +: 8])
                    $fatal(1,"[TB_ERROR] value %d position %d",value,p);
                #1 clk=1; #1 clk=0;
            end
        end
        $display("PASS 1024 inputs and 12 scan positions");
        $display("[TB_INFO] Simulation Finished!"); $finish;
    end
endmodule
