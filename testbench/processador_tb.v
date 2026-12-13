`timescale 1ns/1ps

module processador_tb;

    reg clock;
    reg reset;

    wire [31:0] PC;

    integer erros;
    integer i;

    //Instanciação do processador.
    processador dut (
        .clock(clock),
        .reset(reset),
        .PC(PC)
    );

    //Geração do relógio.
    initial begin
        clock = 0;
        forever #5 clock = ~clock;
    end

    task check32;
        input [31:0] obtido;
        input [31:0] esperado;
        input [511:0] descricao;
        begin
            if (obtido === esperado)
                $display("SUCESSO: %0s", descricao);
            else begin
                erros = erros + 1;
                $display("ERRO: %0s | Obtido=0x%08h (%0d) | Esperado=0x%08h (%0d)",
                         descricao, obtido, $signed(obtido), esperado, $signed(esperado));
            end
        end
    endtask

    //Execução dos testes.
    initial begin
        erros = 0;

        //====================================================================
        // ETAPA 1: Programa padrão carregado de programa.txt (13 instruções)
        //====================================================================
        reset = 1;
        #10;
        reset = 0;

        //Aguarda a execução das 18 instruções efetivas.
        repeat (18) begin
            @(posedge clock);
        end
        #1;

        check32(dut.nucleo.caminho_dados.banco_registradores.registers[3],  32'd13, "ADD calculou 13");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[4],  32'd7,  "SUB calculou 7");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[5],  32'd2,  "AND calculou 2");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[6],  32'd11, "OR calculou 11");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[7],  32'd1,  "SLT calculou 1");
        check32(dut.memoria_dados.memoria[4],                               32'd13, "SW armazenou 13 no endereco 16");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[9],  32'd13, "LW recuperou 13");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[10], 32'd2,  "ANDI calculou 2");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[11], 32'd11, "ORI calculou 11");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[12], 32'd1,  "SLTI calculou 1");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[13], 32'd0,  "BEQ ignorou escrita em x13");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[14], 32'd72, "JAL salvou 72 em x14");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[15], 32'd0,  "JAL ignorou escrita em x15");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[16], 32'd7,  "Instrucao apos JAL executada");
        check32(PC,                                                         32'd80, "Etapa 1: PC terminou em 80");

        //====================================================================
        // ETAPA 2: BNE integrado, imediatos negativos, overflow SLT,
        //          proteção de x0, laço para trás e reset intermediário.
        //====================================================================
        for (i = 0; i < 256; i = i + 1) begin
            dut.memoria_instrucoes.memoria[i] = 32'h00000013; //NOP
            dut.memoria_dados.memoria[i] = 32'd0;
        end
        for (i = 0; i < 32; i = i + 1) begin
            dut.nucleo.caminho_dados.banco_registradores.registers[i] = 32'd0;
        end

        dut.memoria_instrucoes.memoria[0]  = 32'hFFF00093; // 0x00: addi x1, x0, -1 (imm[10]=1)
        dut.memoria_instrucoes.memoria[1]  = 32'h00508093; // 0x04: addi x1, x1, 5  (x1 = 4)
        dut.memoria_instrucoes.memoria[2]  = 32'h001080B3; // 0x08: add  x1, x1, x1 (x1 = 8)
        dut.memoria_instrucoes.memoria[3]  = 32'h80000113; // 0x0C: addi x2, x0, -2048
        dut.memoria_instrucoes.memoria[4]  = 32'h80112193; // 0x10: slti x3, x2, -2047 (1)
        dut.memoria_instrucoes.memoria[5]  = 32'h80012213; // 0x14: slti x4, x2, -2048 (0)
        dut.memoria_instrucoes.memoria[6]  = 32'h001122B3; // 0x18: slt  x5, x2, x1    (1)
        dut.memoria_instrucoes.memoria[7]  = 32'h0020A333; // 0x1C: slt  x6, x1, x2    (0)
        dut.memoria_instrucoes.memoria[8]  = 32'h06400393; // 0x20: addi x7, x0, 100
        dut.memoria_instrucoes.memoria[9]  = 32'hFE23AE23; // 0x24: sw   x2, -4(x7) (addr 96 -> mem[24])
        dut.memoria_instrucoes.memoria[10] = 32'hFFC3A403; // 0x28: lw   x8, -4(x7)
        dut.memoria_instrucoes.memoria[11] = 32'h07B38013; // 0x2C: addi x0, x7, 123 (x0 protegido)
        dut.memoria_instrucoes.memoria[12] = 32'hFFC3A003; // 0x30: lw   x0, -4(x7)  (x0 protegido)
        dut.memoria_instrucoes.memoria[13] = 32'h00209463; // 0x34: bne  x1, x2, 8   (tomado -> 0x3C)
        dut.memoria_instrucoes.memoria[14] = 32'h3E700493; // 0x38: addi x9, x0, 999 (pulada)
        dut.memoria_instrucoes.memoria[15] = 32'h00109463; // 0x3C: bne  x1, x1, 8   (nao tomado -> 0x40)
        dut.memoria_instrucoes.memoria[16] = 32'h00208463; // 0x40: beq  x1, x2, 8   (nao tomado -> 0x44)
        dut.memoria_instrucoes.memoria[17] = 32'h00300513; // 0x44: addi x10, x0, 3  (contador)
        dut.memoria_instrucoes.memoria[18] = 32'h00000593; // 0x48: addi x11, x0, 0  (soma)
        dut.memoria_instrucoes.memoria[19] = 32'h00A585B3; // 0x4C: add  x11, x11, x10
        dut.memoria_instrucoes.memoria[20] = 32'hFFF50513; // 0x50: addi x10, x10, -1
        dut.memoria_instrucoes.memoria[21] = 32'hFE051CE3; // 0x54: bne  x10, x0, -8 (laco para 0x4C)
        dut.memoria_instrucoes.memoria[22] = 32'h0080006F; // 0x58: jal  x0, 8       (x0 protegido, pula 0x5C)
        dut.memoria_instrucoes.memoria[23] = 32'h3E700593; // 0x5C: addi x11, x0, 999 (pulada)
        dut.memoria_instrucoes.memoria[24] = 32'h03700613; // 0x60: addi x12, x0, 55

        @(negedge clock);
        reset = 1;
        #10;
        reset = 0;

        repeat (29) begin
            @(posedge clock);
        end
        #1;

        check32(dut.nucleo.caminho_dados.banco_registradores.registers[0],  32'd0,        "x0 permanece zero");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[1],  32'd8,        "ADDI negativo + RMW no mesmo reg");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[2],  32'hFFFFF800, "ADDI -2048");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[3],  32'd1,        "SLTI negativo (-2048 < -2047)");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[4],  32'd0,        "SLTI igual (-2048 < -2048)");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[5],  32'd1,        "SLT negativo vs positivo");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[6],  32'd0,        "SLT positivo vs negativo");
        check32(dut.memoria_dados.memoria[24],                              32'hFFFFF800, "SW com offset negativo");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[8],  32'hFFFFF800, "LW com offset negativo");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[9],  32'd0,        "BNE tomado pulou instrucao");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[10], 32'd0,        "Laco com BNE para tras zerou contador");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[11], 32'd6,        "Laco com BNE somou 3+2+1=6 e JAL x0 preservou");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[12], 32'd55,       "Instrucao apos JAL x0 executada");
        check32(PC,                                                         32'd100,      "Etapa 2: PC terminou em 100");

        //Reset durante execução.
        #2;
        reset = 1;
        #1;
        check32(PC, 32'd0, "Reset assincrono zerou PC em execucao");

        $display("--------------------------------");
        $display("Teste integrado finalizado. Falhas: %0d", erros);
        if (erros != 0)
            $fatal(1);

        $finish;
    end

endmodule
