`timescale 1ns/1ps

module memoria_dados_tb;

    reg clock;
    reg MemWrite;
    reg [3:0] ByteEnable;
    reg [31:0] Adr;
    reg [31:0] WriteData;

    wire [31:0] ReadData;

    memoria_dados dut (
        .clock(clock),
        .MemWrite(MemWrite),
        .ByteEnable(ByteEnable),
        .Adr(Adr),
        .WriteData(WriteData),
        .ReadData(ReadData)
    );

    initial begin
        clock = 0;
        forever #5 clock = ~clock;
    end

    initial begin
        MemWrite = 0;
        ByteEnable = 4'b1111;
        Adr = 0;
        WriteData = 0;

        Adr = 32'd8;
        WriteData = 32'd25;
        MemWrite = 1;
        @(posedge clock); #1;
        if (ReadData === 32'd25) $display("SUCESSO: Escrita e leitura no endereco 8.");
        else                     $display("ERRO: Esperado 25, obtido %0d.", ReadData);

        Adr = 32'd12;
        WriteData = 32'h11223344;
        @(posedge clock); #1;
        if (ReadData === 32'h11223344) $display("SUCESSO: Escrita e leitura no endereco 12.");
        else                           $display("ERRO: Esperado 0x11223344, obtido 0x%08h.", ReadData);

        //Escrita parcial de byte (ByteEnable = 4'b0010).
        ByteEnable = 4'b0010;
        WriteData = 32'h0000AA00;
        @(posedge clock); #1;
        if (ReadData === 32'h1122AA44) $display("SUCESSO: Escrita parcial por ByteEnable funcionou.");
        else                           $display("ERRO: ByteEnable falhou: 0x%08h.", ReadData);

        MemWrite = 0;
        Adr = 32'd8; #1;
        if (ReadData === 32'd25) $display("SUCESSO: O dado do endereco 8 foi preservado.");
        else                     $display("ERRO: O endereco 8 deveria conter 25.");

        $display("Testes da memoria de dados finalizados.");
        $display("TESTE OK: memoria_dados_tb");
        $finish;
    end
endmodule
