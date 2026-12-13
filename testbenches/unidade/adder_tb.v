`timescale 1ns/1ps

module adder_tb;

    reg [31:0] operando_a;
    reg [31:0] operando_b;
    wire [31:0] resultado;

    adder dut (
        .operando_a(operando_a),
        .operando_b(operando_b),
        .resultado(resultado)
    );

    initial begin

        //Teste 1.
        operando_a = 100;
        operando_b = 4;
        #1;

        if (resultado !== 104)
            $display("FALHA: 100 + 4");
        else
            $display("SUCESSO: 100 + 4 = 104");

        //Teste 2.
        operando_a = 32'd100;
        operando_b = 32'd20;
        #1;

        if (resultado !== 120)
            $display("FALHA: 100 + 20");
        else
            $display("SUCESSO: 100 + 20 = 120");

        //Teste 3: valores maiores.
        operando_a = 32'h00000100;
        operando_b = 32'h00000008;
        #1;

        if (resultado !== 32'h00000108)
            $display("FALHA: Soma hexadecimal");
        else
            $display("SUCESSO: Soma hexadecimal");

        $display("Testes do somador finalizados.");
        $display("TESTE OK: adder_tb");
        $finish;
    end

endmodule
