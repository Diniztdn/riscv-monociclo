module nucleo(
    //Relógio e reinicialização.
    input wire clock,
    input wire reset,

    //Instrução recebida da memória de instruções.
    input wire [31:0] instrucao,

    //Dado recebido da memória de dados.
    input wire [31:0] ReadData,

    //Sinais para a memória de dados.
    output wire MemWrite,
    output wire [31:0] Adr,
    output wire [31:0] WriteData,

    //Endereço da próxima instrução.
    output wire [31:0] PC
);

    //Fios internos dos sinais de controle.
    wire [1:0] ResultSrc;
    wire PCSrc;
    wire ULASrc;
    wire RegWrite;
    wire [1:0] ImmSrc;
    wire [2:0] ULAControl;
    wire Zero;
    wire Jump;

    //Instanciação do controlador.
    controller controlador (
        .op(instrucao[6:0]),
        .funct3(instrucao[14:12]),
        .funct7b5(instrucao[30]),
        .Zero(Zero),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .PCSrc(PCSrc),
        .ULASrc(ULASrc),
        .RegWrite(RegWrite),
        .Jump(Jump),
        .ImmSrc(ImmSrc),
        .ULAControl(ULAControl)
    );

    //Instanciação do datapath.
    datapath caminho_dados (
        .clock(clock),
        .reset(reset),
        .instrucao(instrucao),
        .ResultSrc(ResultSrc),
        .PCSrc(PCSrc),
        .ULASrc(ULASrc),
        .RegWrite(RegWrite),
        .ImmSrc(ImmSrc),
        .ULAControl(ULAControl),
        .ReadData(ReadData),
        .PC(PC),
        .Adr(Adr),
        .WriteData(WriteData),
        .Zero(Zero)
    );

endmodule
