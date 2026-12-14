`timescale 1ns / 1ps

module MUX#(
    parameter int operand_len =32

)
(   input logic [operand_len-1:0]rs2,
    input logic [operand_len-1:0]imm,
    input logic bit_sel,
    output logic [operand_len-1:0]output_val
    );
        always_comb
        begin
            output_val = (imm&{operand_len{bit_sel}})|(rs2&({operand_len{~bit_sel}}));
        end

endmodule
