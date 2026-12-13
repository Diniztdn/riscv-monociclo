`timescale 1ns/1ps
module nucleo(
    //Relógio e reinicialização.
    input wire clock,
    input wire reset,

    //Instrução recebida da memória de instruções e falha de busca.
    input wire [31:0] instrucao,
    input wire imem_fault,

    //Dado recebido da memória de dados.
    input wire [31:0] ReadData,

    //Sinais para a memória de dados.
    output wire MemWrite,
    output wire [3:0] ByteEnable,
    output wire [31:0] Adr,
    output wire [31:0] WriteData,

    //Endereço da próxima instrução e sinais de controle/status.
    output wire [31:0] PC,
    output wire halt_ecall,
    output wire halt_ebreak,
    output wire illegal,
    output wire fault
);

    //Fios internos dos sinais de controle.
    wire [1:0] ResultSrc;
    wire [1:0] PCSrc;
    wire [1:0] ULASrcA;
    wire ULASrcB;
    wire RegWrite_raw;
    wire MemRead_raw;
    wire MemWrite_raw;
    wire [2:0] ImmSrc;
    wire [3:0] ULAControl;
    wire Zero, LessSigned, LessUnsigned;
    wire mem_fault;

    //Bloqueia escritas quando há instrução ilegal ou falha de memória.
    wire bloqueio = illegal | fault;
    wire RegWrite = RegWrite_raw & ~bloqueio;
    assign MemWrite = MemWrite_raw & ~bloqueio;
    wire pc_enable = ~(bloqueio | halt_ebreak);

    //Instanciação do controlador.
    controller controlador (
        .instrucao(instrucao),
        .Zero(Zero),
        .LessSigned(LessSigned),
        .LessUnsigned(LessUnsigned),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite_raw),
        .MemRead(MemRead_raw),
        .PCSrc(PCSrc),
        .ULASrcA(ULASrcA),
        .ULASrcB(ULASrcB),
        .RegWrite(RegWrite_raw),
        .ImmSrc(ImmSrc),
        .ULAControl(ULAControl),
        .halt_ecall(halt_ecall),
        .halt_ebreak(halt_ebreak),
        .illegal(illegal)
    );

    //Instanciação do datapath.
    datapath caminho_dados (
        .clock(clock),
        .reset(reset),
        .instrucao(instrucao),
        .ResultSrc(ResultSrc),
        .PCSrc(PCSrc),
        .ULASrcA(ULASrcA),
        .ULASrcB(ULASrcB),
        .RegWrite(RegWrite),
        .MemRead(MemRead_raw),
        .MemWrite(MemWrite_raw),
        .ImmSrc(ImmSrc),
        .ULAControl(ULAControl),
        .pc_enable(pc_enable),
        .ReadData(ReadData),
        .PC(PC),
        .Adr(Adr),
        .WriteData(WriteData),
        .ByteEnable(ByteEnable),
        .Zero(Zero),
        .LessSigned(LessSigned),
        .LessUnsigned(LessUnsigned),
        .mem_fault(mem_fault)
    );

    assign fault = imem_fault | mem_fault;

endmodule
