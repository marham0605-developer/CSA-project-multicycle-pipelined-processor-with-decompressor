`timescale 1ns / 1ps

module ProgramCounter#(
        parameter int d = 32
    )(
    input logic clk,
    input logic rst,
    input logic pc_set,
    input logic compressed_check,
    input logic [d-1:0] pc_target,
    output logic [d-1:0] PC
    );

    always_ff @(posedge clk)
    begin
        if(rst)
            PC <= 0;
        else if(pc_set)
            PC <= pc_target;
        else if(compressed_check)
            PC <= PC + 2;
        else
            PC <= PC + 4;
    end

endmodule
