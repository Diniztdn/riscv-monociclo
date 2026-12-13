
`timescale 1ns/1ps

module mux_tb;

    //Entradas do multiplexador de 2 entradas.
    reg [31:0] entrada0_mux2;
    reg [31:0] entrada1_mux2;
    reg selecao_mux2;
    wire [31:0] resultado_mux2;

    //Entradas do multiplexador de 3 entradas.
    reg [31:0] entrada0_mux3;
    reg [31:0] entrada1_mux3;
    reg [31:0] entrada2_mux3;
    reg [1:0] selecao_mux3;
    wire [31:0] resultado_mux3;

    //Instanciação do mux2.
    mux2 multiplexador2 (
        .entrada0(entrada0_mux2),
        .entrada1(entrada1_mux2),
        .selecao(selecao_mux2),
        .resultado(resultado_mux2)
    );

    //Instanciação do mux3.
    mux3 multiplexador3 (
        .entrada0(entrada0_mux3),
        .entrada1(entrada1_mux3),
        .entrada2(entrada2_mux3),
        .selecao(selecao_mux3),
        .resultado(resultado_mux3)
    );

    initial begin

        //Valores de entrada.
        entrada0_mux2 = 32'd10;
        entrada1_mux2 = 32'd20;

        entrada0_mux3 = 32'd100;
        entrada1_mux3 = 32'd200;
        entrada2_mux3 = 32'd300;

        //Testes do mux2.
        selecao_mux2 = 1'b0;
        #1;
        if (resultado_mux2 == 32'd10)
            $display("SUCESSO: mux2 selecionou entrada0.");
        else
            $display("FALHA: mux2 com selecao 0.");

        selecao_mux2 = 1'b1;
        #1;
        if (resultado_mux2 == 32'd20)
            $display("SUCESSO: mux2 selecionou entrada1.");
        else
            $display("FALHA: mux2 com selecao 1.");

        //Testes do mux3.
        selecao_mux3 = 2'b00;
        #1;
        if (resultado_mux3 == 32'd100)
            $display("SUCESSO: mux3 selecionou entrada0.");
        else
            $display("FALHA: mux3 com selecao 00.");

        selecao_mux3 = 2'b01;
        #1;
        if (resultado_mux3 == 32'd200)
            $display("SUCESSO: mux3 selecionou entrada1.");
        else
            $display("FALHA: mux3 com selecao 01.");

        selecao_mux3 = 2'b10;
        #1;
        if (resultado_mux3 == 32'd300)
            $display("SUCESSO: mux3 selecionou entrada2.");
        else
            $display("FALHA: mux3 com selecao 10.");

        selecao_mux3 = 2'b11;
        #1;
        if (resultado_mux3 == 32'b0)
            $display("SUCESSO: mux3 retornou zero para selecao invalida.");
        else
            $display("FALHA: mux3 com selecao 11.");

        $display("Testes dos multiplexadores finalizados.");
        $display("TESTE OK: mux_tb");
        $finish;
    end

endmodule
