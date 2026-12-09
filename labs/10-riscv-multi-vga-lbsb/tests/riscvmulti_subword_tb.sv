module riscvmulti_subword_tb;
  reg clk = 0;
  reg reset = 1;
  wire [31:0] address, writeData;
  wire memWrite;
  reg [31:0] readData;
  reg [31:0] memory [0:255];

  riscvmulti dut(clk, reset, address, writeData, memWrite, readData);

  always #5 clk = ~clk;

  always @(posedge clk) begin
    if (memWrite)
      memory[address[31:2]] <= writeData;
    readData <= memory[address[31:2]];
  end

  function [31:0] encodeI;
    input [11:0] imm;
    input [4:0] rs1, rd;
    input [2:0] funct3;
    input [6:0] opcode;
    begin
      encodeI = {imm, rs1, funct3, rd, opcode};
    end
  endfunction

  function [31:0] encodeS;
    input [11:0] imm;
    input [4:0] rs1, rs2;
    input [2:0] funct3;
    begin
      encodeS = {imm[11:5], rs2, rs1, funct3, imm[4:0], 7'h23};
    end
  endfunction

  initial begin
    memory[0] = encodeI(12'd128, 0, 1, 3'b000, 7'h13); // addi x1, x0, 128
    memory[1] = encodeI(12'd0, 1, 2, 3'b000, 7'h03); // lb x2, 0(x1)
    memory[2] = encodeI(12'd1, 1, 3, 3'b100, 7'h03); // lbu x3, 1(x1)
    memory[3] = encodeI(12'd0, 1, 4, 3'b001, 7'h03); // lh x4, 0(x1)
    memory[4] = encodeI(12'd2, 1, 5, 3'b101, 7'h03); // lhu x5, 2(x1)
    memory[5] = encodeI(12'd2, 1, 6, 3'b001, 7'h03); // lh x6, 2(x1)
    memory[6] = encodeI(12'h055, 0, 7, 3'b000, 7'h13); // addi x7, x0, 0x55
    memory[7] = encodeS(12'd1, 1, 7, 3'b000); // sb x7, 1(x1)
    memory[8] = encodeI(12'h234, 0, 8, 3'b000, 7'h13); // addi x8, x0, 0x234
    memory[9] = encodeS(12'd2, 1, 8, 3'b001); // sh x8, 2(x1)
    memory[10] = encodeI(12'd2, 1, 9, 3'b101, 7'h03); // lhu x9, 2(x1)
    memory[11] = encodeI(12'h0aa, 0, 10, 3'b000, 7'h13); // addi x10, x0, 0xaa
    memory[12] = encodeS(12'd3, 1, 10, 3'b000); // sb x10, 3(x1)
    memory[13] = encodeI(12'd3, 1, 11, 3'b100, 7'h03); // lbu x11, 3(x1)
    memory[14] = 32'h0000006f; // jal x0, 0
    memory[32] = 32'h80017f80;
    repeat (2) @(posedge clk);
    reset = 0;

    repeat (180) @(posedge clk);
    if (dut.RegisterBank[2] !== 32'hffffff80) $fatal(1, "LB sign extension failed");
    if (dut.RegisterBank[3] !== 32'h0000007f) $fatal(1, "LBU lane selection failed");
    if (dut.RegisterBank[4] !== 32'h00007f80) $fatal(1, "LH failed");
    if (dut.RegisterBank[5] !== 32'h00008001) $fatal(1, "LHU failed");
    if (dut.RegisterBank[6] !== 32'hffff8001) $fatal(1, "LH sign extension failed");
    if (dut.RegisterBank[9] !== 32'h00000234) $fatal(1, "SH/LHU failed");
    if (dut.RegisterBank[11] !== 32'h000000aa) $fatal(1, "SB/LBU failed");
    if (memory[32] !== 32'haa345580) $fatal(1, "Subword store corrupted neighboring bytes");
    $display("PASS: byte and halfword loads/stores");
    $finish;
  end
endmodule
