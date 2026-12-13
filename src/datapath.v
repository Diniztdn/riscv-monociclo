`timescale 1ns/1ps
module datapath (
    //Relógio e reinicialização.
    input wire clock,
    input wire reset,

    //Instrução recebida da memória de instruções.
    input wire [31:0] instrucao,

    //Sinais de controle do controlador.
    input wire [1:0] ResultSrc,
    input wire [1:0] PCSrc,
    input wire [1:0] ULASrcA,
    input wire ULASrcB,
    input wire RegWrite,
    input wire MemRead,
    input wire MemWrite,
    input wire [2:0] ImmSrc,
    input wire [3:0] ULAControl,
    input wire pc_enable,

    //Dados recebidos da memória de dados.
    input wire [31:0] ReadData,

    //Saídas para o restante do processador.
    output wire [31:0] PC,
    output wire [31:0] Adr,
    output reg  [31:0] WriteData,
    output reg  [3:0]  ByteEnable,
    output wire Zero,
    output wire LessSigned,
    output wire LessUnsigned,
    output reg  mem_fault
);

    //Fios internos da lógica do PC.
    wire [31:0] proximo_pc;
    wire [31:0] pc_mais_4;
    wire [31:0] endereco_desvio;

    //Fios internos dos operandos e resultados.
    wire [31:0] imediato_extendido;
    wire [31:0] operando_a;
    wire [31:0] operando_b;
    wire [31:0] primeiro_operando_ula;
    wire [31:0] segundo_operando_ula;
    wire [31:0] resultado_ula;
    reg  [31:0] dado_lido_formatado;
    wire [31:0] resultado_escrita;

    wire [2:0] funct3 = instrucao[14:12];

    //Registrador do PC.
    pc registrador_pc (
        .clock(clock),
        .reset(reset),
        .enable(pc_enable),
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

    //Seleciona o próximo endereço do PC: 00 = PC+4, 01 = PC+imm, 10 = (rs1+imm)&~1.
    mux3 multiplexador_pc (
        .entrada0(pc_mais_4),
        .entrada1(endereco_desvio),
        .entrada2({resultado_ula[31:1], 1'b0}),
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

    //Seleciona o primeiro operando da ULA: 00 = rs1, 01 = PC (AUIPC), 10 = 0 (LUI).
    mux3 multiplexador_ula_a (
        .entrada0(operando_a),
        .entrada1(PC),
        .entrada2(32'b0),
        .selecao(ULASrcA),
        .resultado(primeiro_operando_ula)
    );

    //Seleciona o segundo operando da ULA.
    mux2 multiplexador_ula (
        .entrada0(operando_b),
        .entrada1(imediato_extendido),
        .selecao(ULASrcB),
        .resultado(segundo_operando_ula)
    );

    //Unidade Lógica e Aritmética.
    ula unidade_ula (
        .A(primeiro_operando_ula),
        .B(segundo_operando_ula),
        .ULAControl(ULAControl),
        .Result(resultado_ula),
        .Zero(Zero),
        .LessSigned(LessSigned),
        .LessUnsigned(LessUnsigned)
    );

    //Formatação de Load (lb, lh, lw, lbu, lhu) e Store (sb, sh, sw) + detecção de falha.
    always @(*) begin
        mem_fault  = 1'b0;
        ByteEnable = 4'b1111;
        WriteData  = operando_b;
        dado_lido_formatado = ReadData;

        if (MemRead || MemWrite) begin
            if (resultado_ula > 32'h00003FFF) begin
                mem_fault = 1'b1;
            end else begin
                case (funct3[1:0])
                    2'b01: if (resultado_ula[0] != 1'b0)    mem_fault = 1'b1; //lh/sh
                    2'b10: if (resultado_ula[1:0] != 2'b00) mem_fault = 1'b1; //lw/sw
                    default: ;
                endcase
            end
        end

        //Máscara de bytes e alinhamento para escrita (sb, sh, sw).
        if (MemWrite) begin
            case (funct3)
                3'b000: begin //sb
                    ByteEnable = 4'b0001 << resultado_ula[1:0];
                    WriteData  = {4{operando_b[7:0]}};
                end
                3'b001: begin //sh
                    ByteEnable = resultado_ula[1] ? 4'b1100 : 4'b0011;
                    WriteData  = {2{operando_b[15:0]}};
                end
                default: begin //sw
                    ByteEnable = 4'b1111;
                    WriteData  = operando_b;
                end
            endcase
        end

        //Extensão de sinal/zero para leitura (lb, lh, lw, lbu, lhu).
        case (funct3)
            3'b000: begin //lb
                case (resultado_ula[1:0])
                    2'b00: dado_lido_formatado = {{24{ReadData[7]}},  ReadData[7:0]};
                    2'b01: dado_lido_formatado = {{24{ReadData[15]}}, ReadData[15:8]};
                    2'b10: dado_lido_formatado = {{24{ReadData[23]}}, ReadData[23:16]};
                    2'b11: dado_lido_formatado = {{24{ReadData[31]}}, ReadData[31:24]};
                endcase
            end
            3'b001: begin //lh
                dado_lido_formatado = resultado_ula[1] ?
                    {{16{ReadData[31]}}, ReadData[31:16]} :
                    {{16{ReadData[15]}}, ReadData[15:0]};
            end
            3'b100: begin //lbu
                case (resultado_ula[1:0])
                    2'b00: dado_lido_formatado = {24'b0, ReadData[7:0]};
                    2'b01: dado_lido_formatado = {24'b0, ReadData[15:8]};
                    2'b10: dado_lido_formatado = {24'b0, ReadData[23:16]};
                    2'b11: dado_lido_formatado = {24'b0, ReadData[31:24]};
                endcase
            end
            3'b101: begin //lhu
                dado_lido_formatado = resultado_ula[1] ?
                    {16'b0, ReadData[31:16]} :
                    {16'b0, ReadData[15:0]};
            end
            default: dado_lido_formatado = ReadData; //lw
        endcase
    end

    //Seleciona o dado que será escrito no banco de registradores.
    mux3 multiplexador_resultado (
        .entrada0(resultado_ula),
        .entrada1(dado_lido_formatado),
        .entrada2(pc_mais_4),
        .selecao(ResultSrc),
        .resultado(resultado_escrita)
    );

    //Disponibiliza o endereço calculado pela ULA.
    assign Adr = resultado_ula;

endmodule
