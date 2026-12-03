`timescale 1ns/1ps

module CLA_5_Bit;

    reg clk;
    reg [4:0] a_in, b_in;
    wire [4:0] s_out;
    wire cout_out;

    cla5_with_dff dut (
        .clk(clk),
        .a_in(a_in),
        .b_in(b_in),
        .s_out(s_out),
        .cout_out(cout_out)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("cla5_dff.vcd");
        $dumpvars(0, CLA_5_Bit);

        $display("==== START SIM ====");
        $display("  Time | a_in   b_in  | s_out  cout");

        a_in = 5'b00000; b_in = 5'b00000; #2;
        a_in = 5'b00001; b_in = 5'b00001; #10;
        a_in = 5'b00101; b_in = 5'b00011; #10;
        a_in = 5'b01010; b_in = 5'b01101; #10;
        a_in = 5'b10011; b_in = 5'b10001; #10;
        a_in = 5'b11111; b_in = 5'b00001; #10;

        ;
        $finish;
    end

    always @(a_in) begin
        $display("%4dns | %b  %b | %b   %b",
                 $time, a_in, b_in, s_out, cout_out);
    end
endmodule
