`timescale 1ns / 1ps

module Decompressor#(
    parameter int compressed_len = 16,
    parameter int len = 32
)
(
    input logic [compressed_len-1:0] instr_in,
    output logic [len-1:0] instr_out
    );
    
    always_comb
        begin
            instr_out = 32'h00000013; 
            case(instr_in[1:0]) //quadrant check
                2'b00:
                begin
                    case(instr_in[15:13]) //operation deciding 3 bits so a sort of 3 bit opcode
                        3'b000: //addi to stackpointer(x2), needed for stack pointer functionality since 3 bit register addresses can only access x8 to x15
                        begin
                            instr_out[6:0] = 7'b0010011;
                            instr_out[11:7] = {2'b01,instr_in[4:2]};
                            instr_out[14:12] = 3'b000;
                            instr_out[19:15] = 5'b00010;
                            instr_out[31:20] = {2'b00,instr_in[10:7],instr_in[12:11],instr_in[5],instr_in[6],2'b00};
                            if(instr_in[12:5] == 0) instr_out = 32'h00000013; //zero immediate is reserved, keeps the all zero word a nop
                        end
                        3'b010: //lw
                        begin
                            instr_out[6:0] = 7'b0000011;
                            instr_out[11:7] = {2'b01,instr_in[4:2]};
                            instr_out[14:12] = 3'b010;
                            instr_out[19:15] = {2'b01,instr_in[9:7]};
                            instr_out[31:20] = {5'b00000,instr_in[5],instr_in[12:10],instr_in[6],2'b00};
                        end
                        3'b110: //sw
                        begin
                            instr_out[6:0] = 7'b0100011;
                            instr_out[11:7] = {instr_in[11:10],instr_in[6],2'b00};
                            instr_out[14:12] = 3'b010;
                            instr_out[19:15] = {2'b01,instr_in[9:7]};
                            instr_out[24:20] = {2'b01,instr_in[4:2]};
                            instr_out[31:25] = {5'b00000,instr_in[5],instr_in[12]};
                        end
                    endcase
                end                
                
                2'b01:
                begin
                    case(instr_in[15:13])
                        3'b000: //addi
                        begin
                            instr_out[6:0] = 7'b0010011;
                            instr_out[11:7] = {instr_in[11:7]};
                            instr_out[14:12] = 3'b000;
                            instr_out[19:15] = {instr_in[11:7]};
                            instr_out[31:20] = {{7{instr_in[12]}}, instr_in[6:2]};
                        end //li(addi but rs1 is x0)
                        3'b010:
                        begin
                            instr_out[6:0] = 7'b0010011;
                            instr_out[11:7] = {instr_in[11:7]};
                            instr_out[14:12] = 3'b000;
                            instr_out[19:15] = 5'b00000;
                            instr_out[31:20] = {{7{instr_in[12]}}, instr_in[6:2]};
                        end
                        3'b001: //jal
                        begin
                            instr_out[6:0] = 7'b1101111;
                            instr_out[11:7] = 5'b00001;
                            instr_out[20:12] = {9{instr_in[12]}};
                            instr_out[30:21] = {instr_in[8],instr_in[10:9],instr_in[6],instr_in[7],instr_in[2],instr_in[11],instr_in[5:3]};
                            instr_out[31] = instr_in[12];
                        end
                        3'b101: //c.j or jump without linking
                        begin
                            instr_out[6:0] = 7'b1101111;
                            instr_out[11:7] = 5'b00000;
                            instr_out[20:12] = {9{instr_in[12]}};
                            instr_out[30:21] = {instr_in[8],instr_in[10:9],instr_in[6],instr_in[7],instr_in[2],instr_in[11],instr_in[5:3]};
                            instr_out[31] = instr_in[12];
                        end
                        3'b110: //c.beqz( branch if equal to zero)
                        begin
                            instr_out[6:0] = 7'b1100011;
                            instr_out[7] = instr_in[12];
                            instr_out[11:8] = {instr_in[11:10], instr_in[4:3]};
                            instr_out[14:12] = 3'b000;
                            instr_out[19:15] = {2'b01, instr_in[9:7]};
                            instr_out[24:20] = 5'b00000;
                            instr_out[31:25] = {{4{instr_in[12]}}, instr_in[6:5],instr_in[2]};
                        end
                        3'b111: //c.bnez( branch not equal to zero)
                        begin
                            instr_out[6:0] = 7'b1100011;
                            instr_out[7] = instr_in[12];
                            instr_out[11:8] = {instr_in[11:10], instr_in[4:3]};
                            instr_out[14:12] = 3'b001;
                            instr_out[19:15] = {2'b01, instr_in[9:7]};
                            instr_out[24:20] = 5'b00000;
                            instr_out[31:25] = {{4{instr_in[12]}}, instr_in[6:5],instr_in[2]};
                        end
                        3'b100: //ALU Operations 
                        begin
                            case(instr_in[11:10])
                            2'b00: //srli
                            begin
                            instr_out[6:0] = 7'b0010011;
                            instr_out[11:7] = {2'b01,instr_in[9:7]};
                            instr_out[14:12] = 3'b101;
                            instr_out[19:15] = {2'b01,instr_in[9:7]};
                            instr_out[31:20] = {7'b0000000, instr_in[6:2]};
                            if(instr_in[12] == 1) instr_out = 32'h00000013;
                            end
                            2'b01: //srai
                            begin
                            instr_out[6:0] = 7'b0010011;
                            instr_out[11:7] = {2'b01,instr_in[9:7]};
                            instr_out[14:12] = 3'b101;
                            instr_out[19:15] = {2'b01,instr_in[9:7]};
                            instr_out[31:20] = {7'b0100000, instr_in[6:2]};
                            if(instr_in[12] == 1) instr_out = 32'h00000013;
                            end
                            2'b10: //andi
                            begin
                            instr_out[6:0] = 7'b0010011;
                            instr_out[11:7] = {2'b01,instr_in[9:7]};
                            instr_out[14:12] = 3'b111;
                            instr_out[19:15] = {2'b01,instr_in[9:7]};
                            instr_out[31:20] = {{7{instr_in[12]}}, instr_in[6:2]};
                            end    
                            2'b11: //register operations but with rs1 always set to rd
                            begin
                                case(instr_in[6:5]) // picks the operation
                                2'b00: //sub
                                begin
                                    instr_out[6:0] = 7'b0110011;
                                    instr_out[11:7] = {2'b01,instr_in[9:7]};
                                    instr_out[14:12] = 3'b000;
                                    instr_out[19:15] = {2'b01,instr_in[9:7]};
                                    instr_out[24:20] = {2'b01,instr_in[4:2]};
                                    instr_out[31:25] = 7'b0100000;
                                end
                                2'b01: //xor
                                begin
                                    instr_out[6:0] = 7'b0110011;
                                    instr_out[11:7] = {2'b01,instr_in[9:7]};
                                    instr_out[14:12] = 3'b100;
                                    instr_out[19:15] = {2'b01,instr_in[9:7]};
                                    instr_out[24:20] = {2'b01,instr_in[4:2]};
                                    instr_out[31:25] = 7'b0000000;
                                end
                                2'b10://or
                                begin
                                    instr_out[6:0] = 7'b0110011;
                                    instr_out[11:7] = {2'b01,instr_in[9:7]};
                                    instr_out[14:12] = 3'b110;
                                    instr_out[19:15] = {2'b01,instr_in[9:7]};
                                    instr_out[24:20] = {2'b01,instr_in[4:2]};
                                    instr_out[31:25] = 7'b0000000;
                                end
                                2'b11: //and
                                begin
                                    instr_out[6:0] = 7'b0110011;
                                    instr_out[11:7] = {2'b01,instr_in[9:7]};
                                    instr_out[14:12] = 3'b111;
                                    instr_out[19:15] = {2'b01,instr_in[9:7]};
                                    instr_out[24:20] = {2'b01,instr_in[4:2]};
                                    instr_out[31:25] = 7'b0000000;
                                end
                                endcase
                                if(instr_in[12] == 1) instr_out= 32'h00000013; //output nop since this bit being 1 is only allowed in rv64 and not rv32
                            
                            end
                            endcase
                        end
                    endcase
                end
                
                2'b10:
                begin
                    case(instr_in[15:13])
                        3'b000: //slli
                        begin
                            instr_out[6:0] = 7'b0010011;
                            instr_out[11:7] = {instr_in[11:7]};
                            instr_out[14:12] = 3'b001;
                            instr_out[19:15] = {instr_in[11:7]};
                            instr_out[31:20] = {7'b0000000, instr_in[6:2]};
                            if(instr_in[12] == 1) instr_out = 32'h00000013;
                        end
                        3'b010: //lwsp, load word but using the stack pointer since registers are limited to x8-x15
                        begin
                            instr_out[6:0] = 7'b0000011;
                            instr_out[11:7] = {instr_in[11:7]};
                            instr_out[14:12] = 3'b010;
                            instr_out[19:15] = 5'b00010;
                            instr_out[31:20] = {4'b0000, instr_in[3:2], instr_in[12], instr_in[6:4], 2'b00};
                        end
                        3'b100:
                        begin
                            if(instr_in[12] == 1'b0)
                            begin
                                if(instr_in[6:2] == 0) //c.jr, register based jump without linking
                                begin
                                    instr_out[6:0] = 7'b1100111;
                                    instr_out[11:7] = 5'b00000;
                                    instr_out[14:12] = 3'b000;
                                    instr_out[19:15] = instr_in[11:7];
                                    instr_out[31:20] = 12'b000000000000;
                                    if(instr_in[11:7] == 0) instr_out = 32'h00000013; //reserved
                                end
                                else //c.mv, register move
                                begin
                                    instr_out[6:0] = 7'b0110011;
                                    instr_out[11:7] = instr_in[11:7];
                                    instr_out[14:12] = 3'b000;
                                    instr_out[19:15] = 5'b00000;
                                    instr_out[24:20] = instr_in[6:2];
                                    instr_out[31:25] = 7'b0000000;
                                end
                            end
                            else
                            begin
                                if(instr_in[6:2] == 0)
                                begin
                                    if(instr_in[11:7] == 0) instr_out = 32'h00000013; //c.ebreak, nop because this is not included in syllabus
                                    else //c.jalr, register based jump with linking
                                    begin
                                        instr_out[6:0] = 7'b1100111;
                                        instr_out[11:7] = 5'b00001;
                                        instr_out[14:12] = 3'b000;
                                        instr_out[19:15] = instr_in[11:7];
                                        instr_out[31:20] = 12'b000000000000;
                                    end
                                end
                                else //c.add, register based add
                                begin
                                    instr_out[6:0] = 7'b0110011;
                                    instr_out[11:7] = {instr_in[11:7]};
                                    instr_out[14:12] = 3'b000;
                                    instr_out[19:15] = {instr_in[11:7]};
                                    instr_out[24:20] = {instr_in[6:2]};
                                    instr_out[31:25] = 7'b0000000;
                                end
                            end
                        end
                        3'b110: //swsp, store word but using the stack pointer since registers are limited to x8-x15
                        begin
                            instr_out[6:0] = 7'b0100011;
                            instr_out[11:7] = {instr_in[11:9],2'b00};
                            instr_out[14:12] = 3'b010;
                            instr_out[19:15] = {5'b00010};
                            instr_out[24:20] = {instr_in[6:2]};
                            instr_out[31:25] = {4'b0, instr_in[8:7], instr_in[12]};
                        end
                    endcase
                end
                default:
                begin
                    instr_out = 32'h00000013; //nop in default condition
                end
            endcase
        end
    
endmodule
