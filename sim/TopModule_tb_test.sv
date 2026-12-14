`timescale 1ns / 1ps

module tb_main;

    logic clk;
    logic rst_en;

    TopModule #(
        .instruction_memory_depth(256),
        .Data_mem_depth(256)
    ) uut (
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
        #360;
        $finish;
    end

endmodule
