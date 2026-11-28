module processador(
    //Relógio e reinicialização.
    input wire clock,
    input wire reset,

    //Endereço da próxima instrução.
    output wire [31:0] PC
);

    //Fios internos da instrução e da memória de dados.
    wire [31:0] instrucao;
    wire [31:0] ReadData;
    wire [31:0] Adr;
    wire [31:0] WriteData;
    wire MemWrite;

    //Instanciação da memória de instruções.
    memoria_instrucoes memoria_instrucoes (
        .endereco(PC),
        .instrucao(instrucao)
    );

    //Instanciação do núcleo.
    nucleo nucleo (
        .clock(clock),
        .reset(reset),
        .instrucao(instrucao),
        .ReadData(ReadData),
        .MemWrite(MemWrite),
        .Adr(Adr),
        .WriteData(WriteData),
        .PC(PC)
    );

    //Instanciação da memória de dados.
    memoria_dados memoria_dados (
        .clock(clock),
        .MemWrite(MemWrite),
        .Adr(Adr),
        .WriteData(WriteData),
        .ReadData(ReadData)
    );

endmodule
