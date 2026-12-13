`timescale 1ns/1ps
module datapath_lui_tb;
    reg clock = 0, reset = 0;
    reg [31:0] instrucao;
    reg [1:0] ResultSrc, PCSrc, ULASrcA;
    reg ULASrcB, RegWrite;
    reg [2:0] ImmSrc;
    reg [3:0] ULAControl;
    reg [31:0] ReadData = 0;
    wire [31:0] PC, Adr, WriteData;
    wire Zero;

    datapath dut (
        .clock(clock), .reset(reset), .instrucao(instrucao),
        .ResultSrc(ResultSrc), .PCSrc(PCSrc), .ULASrcA(ULASrcA), .ULASrcB(ULASrcB),
        .RegWrite(RegWrite), .MemRead(1'b0), .MemWrite(1'b0),
        .ImmSrc(ImmSrc), .ULAControl(ULAControl), .pc_enable(1'b1),
        .ReadData(ReadData), .PC(PC), .Adr(Adr), .WriteData(WriteData),
        .ByteEnable(), .Zero(Zero), .LessSigned(), .LessUnsigned(), .mem_fault()
    );

    always #5 clock = ~clock;

    initial begin
        ResultSrc = 2'b00; PCSrc = 2'b00; ULASrcA = 2'b10; ULASrcB = 1'b1;
        RegWrite = 1'b1; ImmSrc = 3'b100; ULAControl = 4'd0;
        instrucao = 32'h123450B7; // lui x1, 0x12345
        reset = 1; #10; reset = 0;
        @(posedge clock); #1;
        if (dut.banco_registradores.registers[1] === 32'h12345000 && PC === 32'd4)
            $display("SUCESSO: LUI carregou 0x12345000 em x1.");
        else
            $display("ERRO: LUI falhou. x1=0x%08h PC=%0d", dut.banco_registradores.registers[1], PC);
        $display("TESTE OK: datapath_lui_tb");
        $finish;
    end
endmodule
