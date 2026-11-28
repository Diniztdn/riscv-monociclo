`timescale 1ns/1ps

module ula_tb;

    reg [31:0] A;
    reg [31:0] B;
    reg [2:0] ULAControl;

    wire [31:0] Result;
    wire Zero;

    integer testes;
    integer erros;

    ula uut(
        .A(A),
        .B(B),
        .ULAControl(ULAControl),
        .Result(Result),
        .Zero(Zero)
    );

    task verificar;
        input [31:0] op_a;
        input [31:0] op_b;
        input [2:0] ctrl;
        input [31:0] exp_res;
        input exp_zero;
        input [255:0] nome;
        begin
            A = op_a;
            B = op_b;
            ULAControl = ctrl;
            #1;
            testes = testes + 1;

            if (Result === exp_res && Zero === exp_zero)
                $display("SUCESSO: %0s | Result=0x%08h | Zero=%b", nome, Result, Zero);
            else begin
                erros = erros + 1;
                $display("ERRO: %0s | Obtido=(0x%08h, Z=%b) | Esperado=(0x%08h, Z=%b)",
                         nome, Result, Zero, exp_res, exp_zero);
            end
        end
    endtask

    initial begin
        testes = 0;
        erros = 0;

        //Operações básicas.
        verificar(32'd10, 32'd5, 3'b000, 32'd15, 1'b0, "ADD 10 + 5");
        verificar(32'd10, 32'd5, 3'b001, 32'd5,  1'b0, "SUB 10 - 5");
        verificar(32'd10, 32'd5, 3'b010, 32'd0,  1'b1, "AND 10 & 5 (Zero=1)");
        verificar(32'd10, 32'd5, 3'b011, 32'd15, 1'b0, "OR 10 | 5");
        verificar(32'd10, 32'd5, 3'b101, 32'd0,  1'b1, "SLT 10 < 5");

        //Verificação do flag Zero e wrap-around.
        verificar(32'hFFFFFFFF, 32'd1,          3'b000, 32'd0, 1'b1, "ADD -1 + 1 (Zero=1)");
        verificar(32'h12345678, 32'h12345678,   3'b001, 32'd0, 1'b1, "SUB iguais (Zero=1)");

        //Casos de borda do SLT com sinal e overflow na subtração.
        verificar(-32'sd5,      -32'sd3,      3'b101, 32'd1, 1'b0, "SLT -5 < -3");
        verificar(-32'sd3,      -32'sd5,      3'b101, 32'd0, 1'b1, "SLT -3 < -5");
        verificar(32'h80000000, 32'd1,        3'b101, 32'd1, 1'b0, "SLT INT_MIN < 1 (overflow)");
        verificar(32'd1,        32'h80000000, 3'b101, 32'd0, 1'b1, "SLT 1 < INT_MIN (overflow)");
        verificar(32'h7FFFFFFF, 32'h80000000, 3'b101, 32'd0, 1'b1, "SLT INT_MAX < INT_MIN");
        verificar(32'h80000000, 32'h7FFFFFFF, 3'b101, 32'd1, 1'b0, "SLT INT_MIN < INT_MAX");

        //Código de operação inválido.
        verificar(32'hAAAAAAAA, 32'h55555555, 3'b111, 32'd0, 1'b1, "ULAControl invalido");

        $display("--------------------------------");
        $display("Testes realizados: %0d | Falhas: %0d", testes, erros);

        if (erros != 0)
            $fatal(1);

        $finish;
    end

endmodule
