`timescale 1ns / 1ps

module ALU_control#(
    parameter int ALU_out_len = 4,
    parameter int function_3 = 3,
    parameter int function_7 = 1,
    parameter int Op_in = 2
    )
(   input logic [Op_in-1:0] ALU_op,
    input logic [function_3-1:0] funct_3,
    input logic [function_7-1:0] funct_7,
    output logic [ALU_out_len-1:0] ALU_sel
    );

    always_comb
    begin
        ALU_sel = 4'b0000;

        case(ALU_op)
            2'b00:
            begin
                ALU_sel = 4'b0010;
            end
            2'b01:
            begin
                ALU_sel = 4'b0110;
            end
            2'b10:
            begin
                case(funct_3)
                    3'b000:
                    begin
                        if (funct_7 == 1'b1)
                            ALU_sel = 4'b0110;
                        else
                            ALU_sel = 4'b0010;
                    end
                    3'b001:
                    begin
                        ALU_sel = 4'b0011;
                    end
                    3'b010:
                    begin
                        ALU_sel = 4'b1000;
                    end
                    3'b011:
                    begin
                        ALU_sel = 4'b1001;
                    end
                    3'b100:
                    begin
                        ALU_sel = 4'b0100;
                    end
                    3'b101:
                    begin
                        if (funct_7 == 1'b1)
                            ALU_sel = 4'b0111;
                        else
                            ALU_sel = 4'b0101;
                    end
                    3'b110:
                    begin
                        ALU_sel = 4'b0001;
                    end
                    3'b111:
                    begin
                        ALU_sel = 4'b0000;
                    end
                    default: ALU_sel = 4'b0010;
                endcase
            end
            default: ALU_sel = 4'b0000;
        endcase
    end
endmodule
