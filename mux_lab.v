// test1008: gate-level 2:1 multiplexer
module mux2_gate(input wire p0,p1,s, output wire f);
    wire ns, path0, path1;
    not (ns,s);
    and (path0,p0,ns);
    and (path1,p1,s);
    or  (f,path0,path1);
endmodule

// Extension: select one of four bits using a tree of three multiplexers.
module mux4_tree(input wire [3:0] p, input wire [1:0] sel, output wire f);
    wire lo,hi;
    mux2_gate a(p[0],p[1],sel[0],lo);
    mux2_gate b(p[2],p[3],sel[0],hi);
    mux2_gate c(lo,hi,sel[1],f);
endmodule
