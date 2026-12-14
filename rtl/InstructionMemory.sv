`timescale 1ns / 1ps

module InstructionMemory#(
    parameter int w = 8,
    parameter int d = 40,
    parameter int instr_width = 32
    )
    (
    input logic [instr_width-1:0] PC,
    output logic [instr_width-1:0] instr_out
    );

    logic [w-1:0] instr_mem [d-1:0];

    initial begin
        for (int i = 0; i < d; i++)
            instr_mem[i] = 0;
        $readmemb("InstructionMemory.mem", instr_mem);
    end

    always_comb
    begin
        if (PC + 3 < d)
            instr_out = {instr_mem[PC+3], instr_mem[PC+2], instr_mem[PC+1], instr_mem[PC]};
        else
            instr_out = 32'h00000013;   // fetch past the end of memory returns a NOP
    end
endmodule
