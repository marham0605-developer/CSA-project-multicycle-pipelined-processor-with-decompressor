`timescale 1ns / 1ps

module Control_Unit#(
    parameter int oplen = 7,
    parameter int alu_op = 2
    )
    (input logic [oplen-1:0] opcode,
     input logic compress_check,
     output logic branch,
     output logic jump,
     output logic memread,
     output logic [alu_op-1:0] ALU_Op,
     output logic Memwrite,
     output logic ALUsrc,
     output logic RegWrite,
     output logic [1:0] WBSel
    );

    always_comb begin
        branch   = 0;
        jump     = 0;
        memread  = 0;
        ALU_Op   = 2'b00;
        Memwrite = 0;
        ALUsrc   = 0;
        RegWrite = 0;
        WBSel    = 2'b00;

        case(opcode)
            7'b0110011:
            begin
                RegWrite = 1'b1;
                ALU_Op   = 2'b10;
                WBSel    = 2'b00;
            end
            7'b0010011:
            begin
                RegWrite = 1'b1;
                ALUsrc   = 1'b1;
                ALU_Op   = 2'b10;
                WBSel    = 2'b00;
            end
            7'b0000011:
            begin
                RegWrite = 1'b1;
                memread  = 1'b1;
                ALU_Op   = 2'b00;
                ALUsrc   = 1'b1;
                WBSel    = 2'b01;
            end
            7'b0100011:
            begin
                ALUsrc   = 1'b1;
                Memwrite = 1'b1;
                ALU_Op   = 2'b00;
            end
            7'b1100011:
            begin
                branch   = 1'b1;
                ALU_Op   = 2'b01;
            end
            7'b1100111:
            begin
                RegWrite = 1'b1;
                jump     = 1'b1;
                ALUsrc   = 1'b1;
                ALU_Op   = 2'b00;
                if(compress_check)
                WBSel    = 2'b10;
                else
                WBSel    = 2'b11;
                
            end
            7'b1101111:
            begin
                RegWrite = 1'b1;
                jump     = 1'b1;
                ALUsrc   = 1'b1;
                ALU_Op   = 2'b00;
                if(compress_check)
                WBSel    = 2'b10;
                else
                WBSel    = 2'b11;
            end
            default:;
        endcase
    end
endmodule
