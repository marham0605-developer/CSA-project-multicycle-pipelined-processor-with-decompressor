`timescale 1ns / 1ps

module ALU_main#(
    parameter int operand_len = 32,
    parameter int ALU_sel_len = 4
)
(   input logic[operand_len-1:0] rs1,
    input logic[operand_len-1:0] operand_2,
    input logic[ALU_sel_len-1:0] ALU_sel,
    output logic [operand_len-1:0] out,
    output logic zero,
    output logic lt,
    output logic ltu
    );

    always_comb
    begin
        zero = 0;
        lt   = 0;
        ltu  = 0;
        out  = 0;

        case(ALU_sel)
            4'b0000:
            begin
                out = rs1 & operand_2;
            end
            4'b0001:
            begin
                out = rs1 | operand_2;
            end
            4'b0010:
            begin
                out = rs1 + operand_2;
            end
            4'b0011:
            begin
                out = rs1 << operand_2[4:0];
            end
            4'b0100:
            begin
                out = rs1 ^ operand_2;
            end
            4'b0101:
            begin
                out = rs1 >> operand_2[4:0];
            end
            4'b0111:
            begin
                out = $signed(rs1) >>> operand_2[4:0];
            end
            // sub, slt and sltu share the subtractor and its flags
            4'b0110, 4'b1000, 4'b1001:
            begin
                out = rs1 - operand_2;
                if(out == 0)
                    zero = 1;
                // differing MSBs decide the result directly because the subtraction can overflow;
                // with equal MSBs the sign of the difference is valid
                if(rs1[operand_len-1] != operand_2[operand_len-1])
                begin
                    lt  = rs1[operand_len-1];
                    ltu = operand_2[operand_len-1];
                end
                else
                begin
                    lt  = out[operand_len-1];
                    ltu = out[operand_len-1];
                end
                if(ALU_sel == 4'b1000)
                    out = {{(operand_len-1){1'b0}}, lt};
                else if(ALU_sel == 4'b1001)
                    out = {{(operand_len-1){1'b0}}, ltu};
            end
            default:
            begin
                out = 0;
            end
        endcase
    end
endmodule
