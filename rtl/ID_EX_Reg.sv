`timescale 1ns / 1ps

module ID_EX_Reg#(
    parameter int n = 32,
    parameter int reg_addr = 5,
    parameter int funct3_len = 3,
    parameter int funct7_len = 1,
    parameter int alu_op_len = 2
)
(
    input logic clk,
    input logic reset,
    input logic [n-1:0] PC_in,
    input logic [n-1:0] rs1_data_in,
    input logic [n-1:0] rs2_data_in,
    input logic [n-1:0] imm_in,
    input logic [reg_addr-1:0] rd_in,
    input logic [funct3_len-1:0] funct3_in,
    input logic [funct7_len-1:0] funct7_in,
    input logic ALU_s,
    input logic ALU_s1,
    input logic [alu_op_len-1:0] ALU_o,
    input logic B,
    input logic J,
    input logic Mem_read,
    input logic Mem_write,
    input logic [1:0] WB_s,
    input logic Reg_write,
    output logic [n-1:0] PC_out,
    output logic [n-1:0] rs1_data_out,
    output logic [n-1:0] rs2_data_out,
    output logic [n-1:0] imm_out,
    output logic [reg_addr-1:0] rd_out,
    output logic [funct3_len-1:0] funct3_out,
    output logic [funct7_len-1:0] funct7_out,
    output logic ALU_src,
    output logic ALU_src1,
    output logic [alu_op_len-1:0] ALU_op,
    output logic Branch,
    output logic Jump,
    output logic MemRead,
    output logic MemWrite,
    output logic [1:0] WBSel,
    output logic RegWrite
    );

    always_ff @(posedge clk)
    begin
        if(reset)
        begin
            PC_out <= 0;
            rs1_data_out <= 0;
            rs2_data_out <= 0;
            imm_out <= 0;
            rd_out <= 0;
            funct3_out <= 0;
            funct7_out <= 0;
            ALU_src <= 0;
            ALU_src1 <= 0;
            ALU_op <= 0;
            Branch <= 0;
            Jump <= 0;
            MemRead <= 0;
            MemWrite <= 0;
            WBSel <= 0;
            RegWrite <= 0;
        end
        else
        begin
            PC_out <= PC_in;
            rs1_data_out <= rs1_data_in;
            rs2_data_out <= rs2_data_in;
            imm_out <= imm_in;
            rd_out <= rd_in;
            funct3_out <= funct3_in;
            funct7_out <= funct7_in;
            ALU_src <= ALU_s;
            ALU_src1 <= ALU_s1;
            ALU_op <= ALU_o;
            WBSel <= WB_s;
            Branch <= B;
            Jump <= J;
            MemRead <= Mem_read;
            MemWrite <= Mem_write;
            RegWrite <= Reg_write;
        end
    end

endmodule
