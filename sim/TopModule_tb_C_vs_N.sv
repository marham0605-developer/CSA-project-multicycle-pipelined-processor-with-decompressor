`timescale 1ns / 1ps

module tb_1;

    logic clk;
    logic rst_en;

    TopModule uut (
        .clk(clk),
        .rst_en(rst_en)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst_en = 1;
        #20;
        rst_en = 0;
        #100;
        $finish;
    end

endmodule
