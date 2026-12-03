module dff(input clk,input d,output reg q);
    always @(posedge clk)
        q <= d;
endmodule

module inverter(input a, output y);
    nand(y,a,a);
endmodule

module nand2(input a,b, output y);
    nand(y,a,b);
endmodule

module nand3(input a,b,c, output y);
    wire t1,t2;
    nand(t1,a,b);
    nand(t2,t1,t1);
    nand(y,t2,c);
endmodule

module nand4(input a,b,c,d, output y);
    wire t1,t2,t3,t4;
    nand(t1,a,b);
    nand(t2,t1,t1);
    nand(t3,c,d);
    nand(t4,t3,t3);
    nand(y,t2,t4);
endmodule

module nand5(input a,b,c,d,e, output y);
    wire t1,t2,t3,t4,t5,t6;
    nand(t1,a,b);
    nand(t2,t1,t1);
    nand(t3,c,d);
    nand(t4,t3,t3);
    nand(t5,t2,t4);
    nand(t6,t5,t5);
    nand(y,t6,e);
endmodule

module xor2(input a,b, output y);
    wire n1, n2, n3;
    nand(n1,a,b);
    nand(n2,a,n1);
    nand(n3,b,n1);
    nand(y,n2,n3);
endmodule


module cla5(
    input [4:0]a,
    input [4:0]b,
    output [4:0]s,
    output cout
);

    wire [4:0]p;
    wire [4:0]ng;
    wire [4:0]g;

    wire c0,c1,c2,c3,c4,c5;

    assign c0 = 1'b0;

    xor2 xp0(a[0], b[0], p[0]);
    xor2 xp1(a[1], b[1], p[1]);
    xor2 xp2(a[2], b[2], p[2]);
    xor2 xp3(a[3], b[3], p[3]);
    xor2 xp4(a[4], b[4], p[4]);

    nand2 ng0(a[0], b[0], ng[0]);
    nand2 ng1(a[1], b[1], ng[1]);
    nand2 ng2(a[2], b[2], ng[2]);
    nand2 ng3(a[3], b[3], ng[3]);
    nand2 ng4(a[4], b[4], ng[4]);

    inverter xg0(ng[0], g[0]);
    inverter xg1(ng[1], g[1]);
    inverter xg2(ng[2], g[2]);
    inverter xg3(ng[3], g[3]);
    inverter xg4(ng[4], g[4]);

    assign c1 = g[0];

    wire t1a;
    nand2 n21(p[1], g[0], t1a);
    nand2 n22(ng[1], t1a, c2);

    wire t2a, t2b;
    nand2 n31(p[2], g[1], t2a);
    nand3 n32(p[2], p[1], g[0], t2b);
    nand3 n33(ng[2], t2a, t2b, c3);

    wire t3a, t3b, t3c;
    nand2 n41(p[3], g[2], t3a);
    nand3 n42(p[3], p[2], g[1], t3b);
    nand4 n43(p[3], p[2], p[1], g[0], t3c);
    nand4 n44(ng[3], t3a, t3b, t3c, c4);

    wire t4a, t4b, t4c, t4d;
    nand2 n51(p[4], g[3], t4a);
    nand3 n52(p[4], p[3], g[2], t4b);
    nand4 n53(p[4], p[3], p[2], g[1], t4c);
    nand5 n54(p[4], p[3], p[2], p[1], g[0], t4d);
    nand5 n55(ng[4], t4a, t4b, t4c, t4d, c5);

    assign cout = c5;

    xor2 xs0(p[0], c0, s[0]);
    xor2 xs1(p[1], c1, s[1]);
    xor2 xs2(p[2], c2, s[2]);
    xor2 xs3(p[3], c3, s[3]);
    xor2 xs4(p[4], c4, s[4]);

endmodule


module cla5_with_dff(
    input        clk,
    input  [4:0] a_in,
    input  [4:0] b_in,
    output reg [4:0] s_out,
    output reg       cout_out
);

    reg [4:0] a, b;

    always @(posedge clk) begin
        a <= a_in;
        b <= b_in;
    end

    wire [4:0] s;
    wire cout;

    cla5 dut (
        .a(a),
        .b(b),
        .s(s),
        .cout(cout)
    );

    always @(posedge clk) begin
        s_out <= s;
        cout_out <= cout;
    end

endmodule
