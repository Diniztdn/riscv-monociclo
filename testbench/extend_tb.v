module extend_tb;

    reg [31:7] instr;
    reg [1:0] immsrc;
    wire [31:0] immext;

    integer testes = 0;
    integer erros = 0;

    extend uut (
        .instr(instr),
        .immsrc(immsrc),
        .immext(immext)
    );

    task verificar;
        input [1:0] formato;
        input [31:0] esperado;
        begin
            #10;
            testes = testes + 1;

            if (immext === esperado) begin
                $display("SUCESSO: immsrc=%b | Resultado=%h", formato, immext);
            end
            else begin
                $display("ERRO: immsrc=%b | Obtido=%h | Esperado=%h",
                         formato, immext, esperado);
                erros = erros + 1;
            end
        end
    endtask

    initial begin
        //Formato I: imediato positivo.
        instr = {12'h123, 13'b0};
        immsrc = 2'b00;
        verificar(2'b00, 32'h00000123);

        //Formato I: imediato negativo.
        instr = {12'hFED, 13'b0};
        immsrc = 2'b00;
        verificar(2'b00, 32'hFFFFFFED);

        //Formato S: imediato positivo.
        instr = {7'h09, 13'b0, 5'h03};
        immsrc = 2'b01;
        verificar(2'b01, 32'h00000123);

        //Formato S: imediato negativo.
        instr = {7'h7F, 13'b0, 5'h0D};
        immsrc = 2'b01;
        verificar(2'b01, 32'hFFFFFFED);

        //Formato B: deslocamento positivo de 20 bytes.
        instr = {1'b0, 6'b0, 13'b0, 4'b1010, 1'b0};
        immsrc = 2'b10;
        verificar(2'b10, 32'h00000014);

        //Formato J: deslocamento positivo de 0x1400.
        instr = {1'b0, 10'h200, 1'b0, 8'h01, 5'b0};
        immsrc = 2'b11;
        verificar(2'b11, 32'h00001400);

        //Resultado dos testes.
        $display("--------------------------------");
        $display("Total de testes: %0d", testes);
        $display("Total de erros: %0d", erros);

        if (erros == 0) begin
            $display("Todos os testes passaram.");
        end
        else begin
            $display("Existem testes com falha.");
        end

        $finish;
    end

endmodule
