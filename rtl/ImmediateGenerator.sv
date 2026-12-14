`timescale 1ns / 1ps

module ImmediateGenerator#(
    parameter int len = 32
)
(
    input logic [len-1:0] instr_in,
    output logic [len-1:0] immediate_out
    );

    always_comb
    begin
        case(instr_in[6:0])
            7'b1100111,
            7'b0000011,
            7'b0010011:
            begin
                immediate_out = {{20{instr_in[31]}}, instr_in[31:20]};
            end
            7'b0100011:
            begin
                immediate_out = {{20{instr_in[31]}}, instr_in[31:25], instr_in[11:7]};
            end
            7'b1100011:
            begin
                immediate_out = {{20{instr_in[31]}}, instr_in[7], instr_in[30:25], instr_in[11:8], 1'b0};
            end
            7'b1101111:
            begin
                immediate_out = {{12{instr_in[31]}}, instr_in[19:12], instr_in[20], instr_in[30:21], 1'b0};
            end
            default:
            begin
                immediate_out = 0;
            end
        endcase
    end
endmodule
