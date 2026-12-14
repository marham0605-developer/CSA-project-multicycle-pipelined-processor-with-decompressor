`timescale 1ns / 1ps

module MEM_WB_Reg#(
    parameter int n = 32,
    parameter int reg_addr = 5
    )
    (
    input logic clk,
    input logic reset,
    input logic [n-1:0]read_data_in,
    input logic [n-1:0]ALU_result_in,
    input logic [n-1:0]pc_in,
    input logic [reg_addr-1:0]rd_in,
    input logic [1:0]wbsel,
    input logic regwrite,
    output logic [n-1:0]read_data_out,
    output logic [n-1:0]ALU_result_out,
    output logic [n-1:0]pc_out,
    output logic [reg_addr-1:0]rd_out,
    output logic [1:0]wbsel_out,
    output logic regwrite_out
    );

    always_ff @(posedge clk)
    begin
        if (reset)
        begin
            read_data_out <= 0;
            ALU_result_out <= 0;
            pc_out <= 0;
            rd_out <= 0;
            wbsel_out <= 0;
            regwrite_out <= 0;
        end
        else
        begin
            wbsel_out <= wbsel;
            regwrite_out <= regwrite;
            read_data_out <= read_data_in;
            ALU_result_out <= ALU_result_in;
            pc_out <= pc_in;
            rd_out <= rd_in;
        end
    end
endmodule
