`timescale 1ns / 1ps

module WriteBackMUX#(
    parameter int data_width = 32
    )
    (
    input logic [data_width-1:0] Mem_data_in,
    input logic [data_width-1:0] ALU_data_in,
    input logic [data_width-1:0] PC_data_in,
    input logic [1:0] WBsel,
    output logic [data_width-1:0] data_out
    );

    // 00 ALU, 01 memory, 1x PC + 4 (jal/jalr link)
    always_comb
    begin
        case(WBsel)
            2'b00:   data_out = ALU_data_in;
            2'b01:   data_out = Mem_data_in;
            2'b10:   data_out = PC_data_in + 2;
            2'b11:   data_out = PC_data_in + 4;
            default: data_out = ALU_data_in;
        endcase
    end

endmodule
