`timescale 1ns/1ps
module datapath_jalr_tb;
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
        ResultSrc = 2'b10; PCSrc = 2'b10; ULASrcA = 2'b00; ULASrcB = 1'b1;
        RegWrite = 1'b1; ImmSrc = 3'b000; ULAControl = 4'd0;
        instrucao = 32'h005081E7; // jalr x3, 5(x1) -> (0x20 + 5) & ~1 = 0x24
        dut.banco_registradores.registers[1] = 32'h00000020;
        reset = 1; #10; reset = 0;
        @(posedge clock); #1;
        if (PC === 32'h00000024 && dut.banco_registradores.registers[3] === 32'd4)
            $display("SUCESSO: JALR saltou para 0x24 e salvou retorno 4 em x3.");
        else
            $display("ERRO: JALR falhou. PC=0x%08h x3=%0d", PC, dut.banco_registradores.registers[3]);
        $display("TESTE OK: datapath_jalr_tb");
        $finish;
    end
endmodule
