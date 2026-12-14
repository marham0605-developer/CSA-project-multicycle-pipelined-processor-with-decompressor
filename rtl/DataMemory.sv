`timescale 1ns / 1ps

module DataMemory#(
    parameter int address_len = 32,
    parameter int data_len = 32,
    parameter int data_memory_depth = 80,
    parameter int data_memory_width = 8,
    parameter int funct3_len = 3
)
(   input clk,
    input logic [address_len-1:0]address,
    input logic [data_len-1:0]data_in,
    input logic memRead,
    input logic memWrite,
    input logic [funct3_len-1:0]funct3,
    output logic [data_len-1:0]data_out
    );

    logic [data_memory_width-1:0] data_memory [data_memory_depth-1:0];

    initial begin
        for (int i = 0; i < data_memory_depth; i++)
            data_memory[i] = 0;
        $readmemb("DataMemory.mem", data_memory);
    end

    logic [7:0] sign_deciding_byte;

    always_comb
    begin
        data_out = 0;
        sign_deciding_byte = 0;
        if(memRead)
        begin
            case(funct3)
                3'b000:
                begin
                    sign_deciding_byte = data_memory[address];
                    data_out = {{24{sign_deciding_byte[7]}}, data_memory[address]};
                end
                3'b001:
                begin
                    sign_deciding_byte = data_memory[address+1];
                    data_out = {{16{sign_deciding_byte[7]}}, data_memory[address+1], data_memory[address]};
                end
                3'b010:
                begin
                    data_out = {data_memory[address+3], data_memory[address+2], data_memory[address+1], data_memory[address]};
                end
                3'b100:
                begin
                    data_out = {24'b0, data_memory[address]};
                end
                3'b101:
                begin
                    data_out = {16'b0, data_memory[address+1], data_memory[address]};
                end
                default:
                begin
                    data_out = 0;
                end
            endcase
        end
    end

    always_ff @(posedge clk)
    begin
        if(memWrite)
        begin
            case(funct3)
                3'b000:
                begin
                    data_memory[address] <= data_in[7:0];
                end
                3'b001:
                begin
                    data_memory[address+1] <= data_in[15:8];
                    data_memory[address]   <= data_in[7:0];
                end
                3'b010:
                begin
                    data_memory[address+3] <= data_in[31:24];
                    data_memory[address+2] <= data_in[23:16];
                    data_memory[address+1] <= data_in[15:8];
                    data_memory[address]   <= data_in[7:0];
                end
                default:;
            endcase
        end
    end

endmodule
