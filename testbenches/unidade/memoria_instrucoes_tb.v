`timescale 1ns/1ps

module memoria_instrucoes_tb;

    reg [31:0] endereco;
    wire [31:0] instrucao;

    integer erros;

    //Instanciação da memória de instruções.
    memoria_instrucoes dut (
        .endereco(endereco),
        .instrucao(instrucao)
    );

    task verificar;
        input [31:0] end_teste;
        input [31:0] esperado;
        input [511:0] descricao;
        begin
            endereco = end_teste;
            #1;
            if (instrucao === esperado)
                $display("SUCESSO: %0s (0x%08h).", descricao, instrucao);
            else begin
                erros = erros + 1;
                $display("ERRO: %0s. Obtido=0x%08h, Esperado=0x%08h.",
                         descricao, instrucao, esperado);
            end
        end
    endtask

    initial begin
        erros = 0;

        //Primeira e segunda instruções do programa.txt atual.
        verificar(32'd0,   32'h00A00093, "Primeira instrucao (addi x1, x0, 10)");
        verificar(32'd4,   32'h00300113, "Segunda instrucao (addi x2, x0, 3)");

        //Última instrução carregada do programa.txt (linha 20, índice 19 -> endereço 76).
        verificar(32'd76,  32'h00700813, "Ultima instrucao do programa (addi x16, x0, 7)");

        //Posições não preenchidas devem conter NOP (addi x0, x0, 0 = 0x00000013).
        verificar(32'd80,  32'h00000013, "Primeira posicao apos o programa contem NOP");
        verificar(32'd100, 32'h00000013, "Posicao intermediaria nao preenchida contem NOP");
        verificar(32'd1020,32'h00000013, "Ultima posicao da memoria contem NOP");

        $display("--------------------------------");
        $display("Testes realizados: 6 | Falhas: %0d", erros);
        $display("Testes da memoria de instrucoes finalizados.");

        if (erros != 0)
            $fatal(1);

        $display("TESTE OK: memoria_instrucoes_tb");
        $finish;
    end

endmodule
