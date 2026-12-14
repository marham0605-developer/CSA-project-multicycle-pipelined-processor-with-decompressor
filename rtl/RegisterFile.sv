`timescale 1ns / 1ps

module RegisterFile#(
    parameter int w = 32,
    parameter int d = 32,
    parameter int address = 5
    )
    (input logic [address-1:0] rs1_in,
    input logic [address-1:0] rs2_in,
    input logic [address-1:0] rd_in,
    input logic [w-1:0] rd_val,
    input logic wt_en,
    input logic clk,
    output logic [w-1:0] rs1_out,
    output logic [w-1:0] rs2_out
    );

    logic [w-1:0] RegFile [d-1:0];

    initial begin
        $readmemb("RegMem.mem", RegFile);
        RegFile[0] = 32'd0;
    end

    // write-through: a register being written back this cycle is read with its new value
    always_comb
    begin
        rs1_out = RegFile[rs1_in];
        rs2_out = RegFile[rs2_in];
    end

    always_ff @(posedge clk)
    begin
        if (wt_en && (rd_in != 0))
            RegFile[rd_in] <= rd_val;
    end
endmodule
