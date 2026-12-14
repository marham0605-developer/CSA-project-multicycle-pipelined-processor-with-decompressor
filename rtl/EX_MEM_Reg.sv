`timescale 1ns / 1ps

module EX_MEM_Reg#(
    parameter int n = 32,
    parameter int reg_addr = 5,
    parameter int funct3_len = 3
    )
    (
    input logic clk,
    input logic reset,
    input logic [n-1:0]ALU_result_in,
    input logic [n-1:0]write_data_in,
    input logic [n-1:0]pc_in,
    input logic [n-1:0]target_in,
    input logic [reg_addr-1:0]rd_in,
    input logic [funct3_len-1:0]funct3_in,
    input logic zero_in,
    input logic lt,
    input logic ltu,
    input logic memwrite,
    input logic memread,
    input logic branch,
    input logic jump,
    input logic regwrite,
    input logic [1:0]wbsel,
    output logic [n-1:0]ALU_result_out,
    output logic [n-1:0]write_data_out,
    output logic [n-1:0]pc_out,
    output logic [n-1:0]target_out,
    output logic [reg_addr-1:0]rd_out,
    output logic [funct3_len-1:0]funct3_out,
    output logic memwrite_out,
    output logic memread_out,
    output logic branch_out,
    output logic jump_out,
    output logic regwrite_out,
    output logic [1:0]wbsel_out,
    output logic zero_out,
    output logic lt_out,
    output logic ltu_out
    );

    always_ff @(posedge clk)
    begin
        if (reset)
        begin
            ALU_result_out <= 0;
            write_data_out <= 0;
            pc_out <= 0;
            target_out <= 0;
            rd_out <= 0;
            funct3_out <= 0;
            zero_out <= 0;
            lt_out <= 0;
            ltu_out <= 0;
            memwrite_out <= 0;
            memread_out <= 0;
            branch_out <= 0;
            jump_out <= 0;
            regwrite_out <= 0;
            wbsel_out <= 0;
        end
        else
        begin
            ALU_result_out <= ALU_result_in;
            write_data_out <= write_data_in;
            pc_out <= pc_in;
            target_out <= target_in;
            rd_out <= rd_in;
            funct3_out <= funct3_in;
            zero_out <= zero_in;
            lt_out <= lt;
            ltu_out <= ltu;
            wbsel_out <= wbsel;
            memwrite_out <= memwrite;
            memread_out <= memread;
            branch_out <= branch;
            jump_out <= jump;
            regwrite_out <= regwrite;
        end
    end
endmodule
