`timescale 1ns/1ps
module processador(
    //Relógio e reinicialização.
    input wire clock,
    input wire reset,

    //Endereço da próxima instrução e sinais de status.
    output wire [31:0] PC,
    output wire halt_ecall,
    output wire halt_ebreak,
    output wire illegal,
    output wire fault
);

    //Fios internos da instrução e da memória de dados.
    wire [31:0] instrucao;
    wire imem_fault;
    wire [31:0] ReadData;
    wire [31:0] Adr;
    wire [31:0] WriteData;
    wire [3:0] ByteEnable;
    wire MemWrite;

    //Instanciação da memória de instruções.
    memoria_instrucoes memoria_instrucoes (
        .endereco(PC),
        .instrucao(instrucao),
        .fault(imem_fault)
    );

    //Instanciação do núcleo.
    nucleo nucleo (
        .clock(clock),
        .reset(reset),
        .instrucao(instrucao),
        .imem_fault(imem_fault),
        .ReadData(ReadData),
        .MemWrite(MemWrite),
        .ByteEnable(ByteEnable),
        .Adr(Adr),
        .WriteData(WriteData),
        .PC(PC),
        .halt_ecall(halt_ecall),
        .halt_ebreak(halt_ebreak),
        .illegal(illegal),
        .fault(fault)
    );

    //Instanciação da memória de dados.
    memoria_dados memoria_dados (
        .clock(clock),
        .MemWrite(MemWrite),
        .ByteEnable(ByteEnable),
        .Adr(Adr),
        .WriteData(WriteData),
        .ReadData(ReadData)
    );

endmodule
