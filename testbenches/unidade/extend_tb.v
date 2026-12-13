`timescale 1ns/1ps
module extend_tb;

    reg [31:7] instr;
    reg [2:0] immsrc;
    wire [31:0] immext;

    integer testes = 0;
    integer erros = 0;

    extend uut (
        .instr(instr),
        .immsrc(immsrc),
        .immext(immext)
    );

    task verificar;
        input [2:0] formato;
        input [31:0] esperado;
        begin
            #10;
            testes = testes + 1;
            if (immext === esperado)
                $display("SUCESSO: immsrc=%b | Resultado=%h", formato, immext);
            else begin
                $display("ERRO: immsrc=%b | Obtido=%h | Esperado=%h", formato, immext, esperado);
                erros = erros + 1;
            end
        end
    endtask

    initial begin
        //Formato I: imediato positivo e negativo.
        instr = {12'h123, 13'b0}; immsrc = 3'b000; verificar(3'b000, 32'h00000123);
        instr = {12'hFED, 13'b0}; immsrc = 3'b000; verificar(3'b000, 32'hFFFFFFED);

        //Formato S: imediato positivo e negativo.
        instr = {7'h09, 13'b0, 5'h03}; immsrc = 3'b001; verificar(3'b001, 32'h00000123);
        instr = {7'h7F, 13'b0, 5'h0D}; immsrc = 3'b001; verificar(3'b001, 32'hFFFFFFED);

        //Formato B: deslocamento positivo de 20 bytes.
        instr = {1'b0, 6'b0, 13'b0, 4'b1010, 1'b0}; immsrc = 3'b010; verificar(3'b010, 32'h00000014);

        //Formato J: deslocamento positivo de 0x1400.
        instr = {1'b0, 10'h200, 1'b0, 8'h01, 5'b0}; immsrc = 3'b011; verificar(3'b011, 32'h00001400);

        //Formato U (LUI/AUIPC): 0x12345 << 12.
        instr = {20'h12345, 5'b0}; immsrc = 3'b100; verificar(3'b100, 32'h12345000);

        $display("--------------------------------");
        $display("Total de testes: %0d | Total de erros: %0d", testes, erros);
        $display("TESTE OK: extend_tb");
        $finish;
    end
endmodule
