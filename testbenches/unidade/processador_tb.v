`timescale 1ns/1ps

module processador_tb;

    reg clock;
    reg reset;

    wire [31:0] PC;
    wire halt_ecall, halt_ebreak, illegal, fault;

    integer erros;
    integer i;

    processador dut (
        .clock(clock),
        .reset(reset),
        .PC(PC),
        .halt_ecall(halt_ecall),
        .halt_ebreak(halt_ebreak),
        .illegal(illegal),
        .fault(fault)
    );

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

    initial begin
        erros = 0;

        //====================================================================
        // ETAPA 1: Programa padrão carregado de programa.txt
        //====================================================================
        reset = 1;
        #10;
        reset = 0;

        repeat (18) @(posedge clock);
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
        // ETAPA 2: Novas instruções (LUI, AUIPC, JALR, BGE, LB/SB, ECALL)
        //====================================================================
        for (i = 0; i < 2048; i = i + 1) begin
            dut.memoria_instrucoes.memoria[i] = 32'h00000013;
            dut.memoria_dados.memoria[i] = 32'd0;
        end
        for (i = 0; i < 32; i = i + 1)
            dut.nucleo.caminho_dados.banco_registradores.registers[i] = 32'd0;

        dut.memoria_instrucoes.memoria[0] = 32'h123450B7; // 0x00: lui  x1, 0x12345
        dut.memoria_instrucoes.memoria[1] = 32'h00001117; // 0x04: auipc x2, 1 (0x04 + 0x1000 = 0x1004)
        dut.memoria_instrucoes.memoria[2] = 32'hFF000193; // 0x08: addi x3, x0, -16
        dut.memoria_instrucoes.memoria[3] = 32'h00300023; // 0x0C: sb   x3, 0(x0) (mem[0][7:0] = 0xF0)
        dut.memoria_instrucoes.memoria[4] = 32'h00000203; // 0x10: lb   x4, 0(x0) (x4 = 0xFFFFFFF0 = -16)
        dut.memoria_instrucoes.memoria[5] = 32'h00004283; // 0x14: lbu  x5, 0(x0) (x5 = 0x000000F0 = 240)
        dut.memoria_instrucoes.memoria[6] = 32'h0042D463; // 0x18: bge  x5, x4, 8 (240 >= -16 -> 0x20)
        dut.memoria_instrucoes.memoria[7] = 32'h3E700313; // 0x1C: addi x6, x0, 999 (pulada)
        dut.memoria_instrucoes.memoria[8] = 32'h02800393; // 0x20: addi x7, x0, 0x28
        dut.memoria_instrucoes.memoria[9] = 32'h00438067; // 0x24: jalr x0, 4(x7) (salta para 0x2C)
        dut.memoria_instrucoes.memoria[10]= 32'h3E700313; // 0x28: addi x6, x0, 999 (pulada)
        dut.memoria_instrucoes.memoria[11]= 32'h00000073; // 0x2C: ecall

        @(negedge clock);
        reset = 1;
        #10;
        reset = 0;

        repeat (9) @(posedge clock);
        #1;

        check32(dut.nucleo.caminho_dados.banco_registradores.registers[1], 32'h12345000, "LUI carregou 0x12345000");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[2], 32'h00001004, "AUIPC calculou 0x1004");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[4], 32'hFFFFFFF0, "LB estendeu sinal (-16)");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[5], 32'h000000F0, "LBU estendeu zero (240)");
        check32(dut.nucleo.caminho_dados.banco_registradores.registers[6], 32'd0,        "BGE e JALR pularam instrucoes");
        check32(PC,                                                        32'h0000002C, "JALR saltou para 0x2C");
        check32({31'b0, halt_ecall},                                       32'd1,        "ECALL levantou halt_ecall");

        $display("--------------------------------");
        $display("Teste integrado finalizado. Falhas: %0d", erros);
        if (erros != 0) $fatal(1);
        $display("TESTE OK: processador_tb");
        $finish;
    end
endmodule
