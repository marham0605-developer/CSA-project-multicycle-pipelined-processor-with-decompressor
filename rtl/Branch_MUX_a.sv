`timescale 1ns / 1ps

module Branch_AND_a#(
    parameter int address_len = 32,
    parameter int function_3 = 3
)
(   input logic branch,
    input logic zero,
    input logic lt,
    input logic ltu,
    input logic [function_3-1:0]funct3,
    output logic branch_final

    );

    logic branch_condition;

    always_comb
    begin
        case(funct3)
        3'b000:
        begin
            branch_condition = zero;
        end
        3'b001:
        begin
            branch_condition = ~zero;
        end
         3'b100:
        begin
            branch_condition = lt;
        end
        3'b101:
        begin
            branch_condition = ~lt;
        end
         3'b110:
        begin
            branch_condition = ltu;
        end
        3'b111:
        begin
            branch_condition = ~ltu;
        end
        default:
        branch_condition = 0;
        endcase

        branch_final = branch & branch_condition;
    end
endmodule
