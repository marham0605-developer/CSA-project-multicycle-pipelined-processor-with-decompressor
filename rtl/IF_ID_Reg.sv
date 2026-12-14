`timescale 1ns / 1ps

module IF_ID_Reg#(
    parameter int n = 32
    )
    (
    input logic clk,
    input logic reset,
    input logic [n-1:0]PC_in,
    input logic [n-1:0]Instr,
    output logic [n-1:0]PC_out,
    output logic [n-1:0]Instr_out
    );

    always_ff @(posedge clk)
    begin
        if (reset)
        begin
            PC_out <= 0;
            Instr_out <= 32'h00000013;
        end
        else
        begin
            PC_out <= PC_in;
            Instr_out <= Instr;
        end
    end
endmodule
