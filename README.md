# RISC-V processor with a compressed instruction decoder

This Computer System Architecture project implements a 32-bit processor in SystemVerilog. It runs a mix of 16-bit compressed instructions and 32-bit instructions from the same byte-addressed memory.

[Final project report (PDF)](docs/CSA%20Project%20Report%20Final.pdf) · [Project walkthrough and viva preparation (HTML)](docs/RV32IC_Project_Walkthrough_and_Viva_Prep.html)

Download the HTML file and open it in a browser to view the walkthrough.

## How the processor works

[TopModule.sv](rtl/TopModule.sv) checks the two low bits of the fetched instruction. A value of `11` selects the full 32-bit word. Otherwise, [Decompressor.sv](rtl/Decompressor.sv) expands the low 16 bits before decode. The program counter advances by four or two bytes respectively, unless a taken branch or jump redirects it.

The project includes four pipeline register modules for the IF/ID, ID/EX, EX/MEM and MEM/WB boundaries. The supplied top module connects the datapath directly and leaves these modules uninstantiated.

## Run the main simulation

1. Clone or download the repository. Keep the folders together so Vivado can resolve the relative paths.
2. Open [vivado/project_1.xpr](vivado/project_1.xpr) in Vivado. The project was created in Vivado 2019.1 for the `xc7vx485tffg1157-1` device.
3. Under **Simulation Sources**, select `tb_main` from [TopModule_tb_test.sv](sim/TopModule_tb_test.sv) as the simulation top. Choose **Run Simulation → Run Behavioral Simulation**.
4. Run to 380 ns. Reset is active for the first 20 ns. Inspect `uut.PC_out`, `uut.compress_check`, `uut.instr` and `uut.RFe.RegFile` to follow the mixed instruction stream.

The testbenches generate clock and reset signals and stop at a fixed time. Inspect the waveforms to evaluate results. Neither testbench contains pass/fail assertions.

## Compare instruction sizes

The two short programs load 12 and 5 into registers, then perform addition, subtraction and a bitwise AND. Both should leave x8 equal to 4 and x9 equal to 5.

| Program | File size in instruction memory, including the final loop |
| --- | --- |
| [Compressed](mem/InstructionMemory_5_compressed.mem) | 12 bytes |
| [Standard](mem/InstructionMemory_5_normal.mem) | 24 bytes |

For each run, put a copy of one program in place of `mem/InstructionMemory.mem` in a working copy. Select `tb_1` from [TopModule_tb_C_vs_N.sv](sim/TopModule_tb_C_vs_N.sv), relaunch simulation and run to 120 ns. Restore the original mixed program before returning to `tb_main`.

## Repository contents

| Folder | Contents |
| --- | --- |
| [rtl](rtl/) | Processor datapath, control, decompressor and pipeline register modules |
| [sim](sim/) | Main and comparison testbenches |
| [mem](mem/) | Instruction programs, register initial values and the empty data memory file used after zero initialization |
| [vivado](vivado/) | Project file and original waveform layouts. The legacy layouts refer to an earlier testbench named `tb`. |
| [docs](docs/) | Final report and viva preparation material |
