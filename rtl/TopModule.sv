`timescale 1ns / 1ps

module TopModule#(
    parameter int instr_width = 32,
    parameter int compressed_instr_width = 16,
    parameter int reg_width = 32,
    parameter int PC = 32,
    parameter int reg_address = 5,
    parameter int function_3 = 3,
    parameter int function_7 = 1,
    parameter int immediate_len  = 21,
    parameter int oplen = 7,
    parameter int memory_width = 8,
    parameter int instruction_memory_depth = 50,
    parameter int ALU_Op = 2,
    parameter int RegFile_depth = 32,
    parameter int ALU_sel_len = 4,
    parameter int Data_mem_address_len = 32,
    parameter int Data_mem_depth = 40
    )
    (
    input logic clk,
    input logic rst_en
    );

    logic branch_final;
    logic jump;
    logic pc_redirect;
    logic [PC-1:0] target_address;
    logic [PC-1:0] PC_out;
    logic [instr_width-1:0] instr;
    logic [instr_width-1:0]mem_instr;
    assign pc_redirect = branch_final | jump;
    logic compress_check;

    ProgramCounter#(
        .d(PC))
    PCt(
        .clk(clk),
        .rst(rst_en),
        .pc_set(pc_redirect),
        .pc_target(target_address),
        .compressed_check(compress_check),
        .PC(PC_out)
    );

    InstructionMemory#(
        .w(memory_width),
        .d(instruction_memory_depth),
        .instr_width(instr_width)
    )
    IMm(
        .PC(PC_out),
        .instr_out(mem_instr)
    );


    logic [instr_width-1:0]decomp_instr;
    
    Decompressor#(
        .compressed_len(compressed_instr_width),
        .len(instr_width)
    )
    DCp(
        .instr_in(mem_instr[15:0]),
        .instr_out(decomp_instr)
    );
   
   always_comb
   begin
   compress_check = 0;
       if(mem_instr[1:0] != 2'b11)
       begin
          compress_check = 1'b1;
          instr = decomp_instr;
       end
       else instr = mem_instr;
   end

    logic [reg_address-1:0] rs1_out;
    logic [reg_address-1:0] rs2_out;
    logic [reg_address-1:0] rd_out;
    logic [oplen-1:0] opcode_out;
    logic [function_3-1:0] funct_3;
    logic [function_7-1:0] funct_7;

    always_comb
    begin
        opcode_out = instr[oplen-1:0];
        rs1_out = 0;
        rs2_out = 0;
        rd_out = 0;
        funct_3 = 0;
        funct_7 = 0;
        case(opcode_out)
            7'b0110011: // R-type
            begin
                rd_out = instr[11:7];
                funct_3 = instr[14:12];
                rs1_out = instr[19:15];
                rs2_out = instr[24:20];
                funct_7 = instr[30];
            end
            7'b0010011: // instr[30] belongs to the immediate here, so funct7 stays 0
            begin
                rd_out = instr[11:7];
                funct_3 = instr[14:12];
                rs1_out = instr[19:15];
                if (instr[14:12] == 3'b101)
                    funct_7 = instr[30];
            end
            7'b0100011: // store
            begin
                funct_3 = instr[14:12];
                rs1_out = instr[19:15];
                rs2_out = instr[24:20];
            end
            7'b0000011: // load
            begin
                rd_out = instr[11:7];
                funct_3 = instr[14:12];
                rs1_out = instr[19:15];
            end
            7'b1100011: // branch
            begin
                funct_3 = instr[14:12];
                rs1_out = instr[19:15];
                rs2_out = instr[24:20];
            end
            7'b1101111: // jal
            begin
                rd_out = instr[11:7];
            end
            7'b1100111: // jalr
            begin
                rd_out = instr[11:7];
                funct_3 = instr[14:12];
                rs1_out = instr[19:15];
            end
            default:;
        endcase
    end

    logic memread;
    logic [1:0] WBSel;
    logic [ALU_Op - 1:0] ALU_Opcode;
    logic Memwrite;
    logic ALUsrc;
    logic RegWrite;
    logic branch;

    Control_Unit#(
        .oplen(oplen),
        .alu_op(ALU_Op)
    )
    CUt(
        .opcode(opcode_out),
        .compress_check(compress_check),
        .branch(branch),
        .jump(jump),
        .memread(memread),
        .ALU_Op(ALU_Opcode),
        .Memwrite(Memwrite),
        .ALUsrc(ALUsrc),
        .RegWrite(RegWrite),
        .WBSel(WBSel)
    );

    logic [reg_width-1:0] rs1_val;
    logic [reg_width-1:0] rs2_val;
    logic [reg_width-1:0] data_output_final;

    RegisterFile#(
        .w(reg_width),
        .d(RegFile_depth),
        .address(reg_address)
    )
    RFe (
        .rs1_in(rs1_out),
        .rs2_in(rs2_out),
        .rd_in(rd_out),
        .rd_val(data_output_final),
        .wt_en(RegWrite & ~rst_en),
        .clk(clk),
        .rs1_out(rs1_val),
        .rs2_out(rs2_val)
    );

    logic [reg_width-1:0] immediate_extended;

    ImmediateGenerator#(
        .len(instr_width)
    )
    IMg(
        .instr_in(instr),
        .immediate_out(immediate_extended)
    );

   
    logic [reg_width-1:0] operand_2;

 

    // operand 2: rs2 (0) or immediate (1)
    MUX#(
        .operand_len(reg_width)
    )
    MUx(
        .rs2(rs2_val),
        .imm(immediate_extended),
        .bit_sel(ALUsrc),
        .output_val(operand_2)
    );

    logic zero;
    logic lt;
    logic ltu;
    logic [ALU_sel_len-1:0] ALU_sel;

    ALU_control#(
        .function_3(function_3),
        .function_7(function_7),
        .ALU_out_len(ALU_sel_len),
        .Op_in(ALU_Op)
    )
    ALUc(
        .funct_3(funct_3),
        .funct_7(funct_7),
        .ALU_op(ALU_Opcode),
        .ALU_sel(ALU_sel)
    );

    logic [reg_width-1:0] ALU_data_out;

    ALU_main#(
        .operand_len(reg_width),
        .ALU_sel_len(ALU_sel_len)
    )
    ALu(
        .rs1(rs1_val),
        .operand_2(operand_2),
        .ALU_sel(ALU_sel),
        .out(ALU_data_out),
        .zero(zero),
        .lt(lt),
        .ltu(ltu)
    );

    always_comb
    begin
        if(jump && !opcode_out[3])
            target_address = {ALU_data_out[PC-1:1], 1'b0};
        else
            target_address = PC_out + immediate_extended;
    end

    Branch_AND_a#(
        .address_len(reg_width)
    )
    BRn(
        .branch(branch),
        .zero(zero),
        .lt(lt),
        .ltu(ltu),
        .funct3(funct_3),
        .branch_final(branch_final)
    );

    logic [reg_width-1:0] mem_data_out;

    DataMemory#(
        .address_len(Data_mem_address_len),
        .data_len(reg_width),
        .data_memory_depth(Data_mem_depth),
        .data_memory_width(memory_width),
        .funct3_len(function_3)
    )
    DMm(
        .clk(clk),
        .data_in(rs2_val),
        .memWrite(Memwrite & ~rst_en),
        .funct3(funct_3),
        .data_out(mem_data_out),
        .memRead(memread),
        .address(ALU_data_out)
    );


    WriteBackMUX#(
        .data_width(reg_width)
    )
    WBm(
        .Mem_data_in(mem_data_out),
        .ALU_data_in(ALU_data_out),
        .PC_data_in(PC_out),
        .WBsel(WBSel),
        .data_out(data_output_final)
    );

endmodule
