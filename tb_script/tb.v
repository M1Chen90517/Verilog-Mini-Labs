`timescale 1ns/1ps
`default_nettype none
module tb;
    reg a,b,rst_n,clk,step;
    wire yn,yx,s,c;
    wire [11:0] led;
    wire [3:0] digit;
    wire [7:0] seg;
    reg [7:0] expected [0:10];
    integer i, logfd;
    nand2 n(.a(a),.b(b),.y(yn));
    xor2 x(.a(a),.b(b),.y(yx));
    half_adder h(.a(a),.b(b),.sum(s),.carry(c));
    shift12 l(.clk(step),.rst_n(rst_n),.cnt(26'd49999999),.led(led));
    count11 t(.clk(clk),.rst_n(rst_n),.digit(digit));
    seven_seg d(.digit(digit),.seg(seg));
    initial begin
        logfd = $fopen("vsim.log","w");
        expected[0] = 8'hc0;
        expected[1] = 8'hf9;
        expected[2] = 8'ha4;
        expected[3] = 8'hb0;
        expected[4] = 8'h99;
        expected[5] = 8'h92;
        expected[6] = 8'h82;
        expected[7] = 8'hf8;
        expected[8] = 8'h80;
        expected[9] = 8'h90;
        expected[10] = 8'hff;
        clk=0; step=0; rst_n=1;
        for(i=0;i<4;i=i+1) begin
            {a,b}=i[1:0]; #2;
            $fdisplay(logfd,"[TB_DATA] ab=%b%b nand=%b xor=%b half=%b%b",a,b,yn,yx,c,s);
            if(yn!==(i!=3) || yx!==(a!=b) || {c,s}!==({1'b0,a}+{1'b0,b}))
                $fdisplay(logfd,"[TB_ERROR] combination %d",i);
        end
        rst_n=0; #2;
        if(led!==12'h001 || digit!==0 || seg!==expected[0])
            $fdisplay(logfd,"[TB_ERROR] reset");
        rst_n=1; #2;
        for(i=1;i<=12;i=i+1) begin
            step=1;
            if(i<=11) clk=1;
            #5;
            $fdisplay(logfd,"[TB_MONITOR] i=%d led=%h digit=%d seg=%h",i,led,digit,seg);
            if(led!==(12'h001 << (i%12))) $fdisplay(logfd,"[TB_ERROR] rotation %d",i);
            if(i<=11 && (digit!==i%11 || seg!==expected[i%11]))
                $fdisplay(logfd,"[TB_ERROR] count/display %d",i);
            step=0; clk=0; #5;
        end
        $fdisplay(logfd,"[TB_INFO] Simulation Finished!");
        $fclose(logfd);
        $display("[TB_INFO] Simulation Finished!");
        $finish;
    end
endmodule
`default_nettype wire
