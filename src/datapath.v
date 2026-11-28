module datapath (
    //Relógio e reinicialização.
    input wire clock,
    input wire reset,

    //Instrução recebida da memória de instruções.
    input wire [31:0] instrucao,

    //Sinais de controle do controlador.
    input wire [1:0] ResultSrc,
    input wire PCSrc,
    input wire ULASrc,
    input wire RegWrite,
    input wire [1:0] ImmSrc,
    input wire [2:0] ULAControl,

    //Dados recebidos da memória de dados.
    input wire [31:0] ReadData,

    //Saídas para o restante do processador.
    output wire [31:0] PC,
    output wire [31:0] Adr,
    output wire [31:0] WriteData,
    output wire Zero
);

    //Fios internos da lógica do PC.
    wire [31:0] proximo_pc;
    wire [31:0] pc_mais_4;
    wire [31:0] endereco_desvio;

    //Fios internos dos operandos e resultados.
    wire [31:0] imediato_extendido;
    wire [31:0] operando_a;
    wire [31:0] operando_b;
    wire [31:0] segundo_operando_ula;
    wire [31:0] resultado_ula;
    wire [31:0] resultado_escrita;

    //Registrador do PC.
    pc registrador_pc (
        .clock(clock),
        .reset(reset),
        .proximo_pc(proximo_pc),
        .pc_atual(PC)
    );

    //Calcula PC + 4.
    adder somador_pc (
        .operando_a(PC),
        .operando_b(32'd4),
        .resultado(pc_mais_4)
    );

    //Calcula PC + imediato.
    adder somador_desvio (
        .operando_a(PC),
        .operando_b(imediato_extendido),
        .resultado(endereco_desvio)
    );

    //Seleciona o próximo endereço do PC.
    mux2 multiplexador_pc (
        .entrada0(pc_mais_4),
        .entrada1(endereco_desvio),
        .selecao(PCSrc),
        .resultado(proximo_pc)
    );

    //Unidade de extensão de imediatos.
    extend unidade_extensao (
        .instr(instrucao[31:7]),
        .immsrc(ImmSrc),
        .immext(imediato_extendido)
    );

    //Banco de registradores.
    registerfile banco_registradores (
        .clk(clock),
        .we3(RegWrite),
        .a1(instrucao[19:15]),
        .a2(instrucao[24:20]),
        .a3(instrucao[11:7]),
        .wd3(resultado_escrita),
        .rd1(operando_a),
        .rd2(operando_b)
    );

    //Seleciona o segundo operando da ULA.
    mux2 multiplexador_ula (
        .entrada0(operando_b),
        .entrada1(imediato_extendido),
        .selecao(ULASrc),
        .resultado(segundo_operando_ula)
    );

    //Unidade Lógica e Aritmética.
    ula unidade_ula (
        .A(operando_a),
        .B(segundo_operando_ula),
        .ULAControl(ULAControl),
        .Result(resultado_ula),
        .Zero(Zero)
    );

    //Seleciona o dado que será escrito no banco de registradores.
    mux3 multiplexador_resultado (
        .entrada0(resultado_ula),
        .entrada1(ReadData),
        .entrada2(pc_mais_4),
        .selecao(ResultSrc),
        .resultado(resultado_escrita)
    );

    //Disponibiliza o endereço calculado pela ULA.
    assign Adr = resultado_ula;

    //Disponibiliza o segundo dado lido do banco de registradores.
    assign WriteData = operando_b;

endmodule
