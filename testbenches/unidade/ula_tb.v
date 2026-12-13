`timescale 1ns/1ps
module ula_tb;

    reg [31:0] A;
    reg [31:0] B;
    reg [3:0] ULAControl;

    wire [31:0] Result;
    wire Zero, LessSigned, LessUnsigned;

    integer testes = 0;
    integer erros = 0;

    ula uut(
        .A(A),
        .B(B),
        .ULAControl(ULAControl),
        .Result(Result),
        .Zero(Zero),
        .LessSigned(LessSigned),
        .LessUnsigned(LessUnsigned)
    );

    task verificar;
        input [31:0] op_a, op_b;
        input [3:0] ctrl;
        input [31:0] exp_res;
        input exp_zero;
        input [255:0] nome;
        begin
            A = op_a; B = op_b; ULAControl = ctrl; #1;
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
        verificar(32'd10,        32'd5,        4'd0, 32'd15,        1'b0, "ADD");
        verificar(32'd10,        32'd5,        4'd1, 32'd5,         1'b0, "SUB");
        verificar(32'd10,        32'd5,        4'd2, 32'd0,         1'b1, "AND");
        verificar(32'd10,        32'd5,        4'd3, 32'd15,        1'b0, "OR");
        verificar(32'hF0F0,      32'h0FF0,     4'd4, 32'h0000FF00,  1'b0, "XOR");
        verificar(32'd1,         32'd4,        4'd5, 32'd16,        1'b0, "SLL");
        verificar(32'h80000000,  32'd4,        4'd6, 32'h08000000,  1'b0, "SRL");
        verificar(32'h80000000,  32'd4,        4'd7, 32'hF8000000,  1'b0, "SRA");
        verificar(-32'sd5,       32'sd3,       4'd8, 32'd1,         1'b0, "SLT (-5 < 3)");
        verificar(-32'sd5,       32'sd3,       4'd9, 32'd0,         1'b1, "SLTU (0xFFFFFFFB < 3)");

        $display("--------------------------------");
        $display("Testes realizados: %0d | Falhas: %0d", testes, erros);
        $display("TESTE OK: ula_tb");
        $finish;
    end
endmodule
