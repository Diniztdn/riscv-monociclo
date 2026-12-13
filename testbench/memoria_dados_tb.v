`timescale 1ns/1ps

module memoria_dados_tb;

    reg clock;
    reg MemWrite;
    reg [31:0] Adr;
    reg [31:0] WriteData;

    wire [31:0] ReadData;

    //Instanciação da memória de dados.
    memoria_dados dut (
        .clock(clock),
        .MemWrite(MemWrite),
        .Adr(Adr),
        .WriteData(WriteData),
        .ReadData(ReadData)
    );

    //Geração do relógio.
    initial begin
        clock = 0;
        forever #5 clock = ~clock;
    end

    //Execução dos testes.
    initial begin
        MemWrite = 0;
        Adr = 0;
        WriteData = 0;

        //Teste 1: Escrita no endereço 8.
        Adr = 32'd8;
        WriteData = 32'd25;
        MemWrite = 1;

        @(posedge clock);
        #1;

        if (ReadData === 32'd25)
            $display("SUCESSO: Escrita e leitura no endereco 8.");
        else
            $display("ERRO: Esperado 25, obtido %0d.", ReadData);

        //Teste 2: Escrita em outro endereço.
        Adr = 32'd12;
        WriteData = 32'd50;

        @(posedge clock);
        #1;

        if (ReadData === 32'd50)
            $display("SUCESSO: Escrita e leitura no endereco 12.");
        else
            $display("ERRO: Esperado 50, obtido %0d.", ReadData);

        //Teste 3: Verifica se a primeira posição preservou seu valor.
        MemWrite = 0;
        Adr = 32'd8;
        #1;

        if (ReadData === 32'd25)
            $display("SUCESSO: O dado do endereço 8 foi preservado.");
        else
            $display("ERRO: O endereço 8 deveria conter 25.");

        //Teste 4: Verifica se a escrita desabilitada impede alterações.
        Adr = 32'd16;
        WriteData = 32'd100;
        #1;

        if (ReadData === 32'bx)
            $display("SUCESSO: Posição nao inicializada permanece desconhecida.");
        else
            $display("OBSERVACAO: Posição 16 contém %0d.", ReadData);

        $display("Testes da memória de dados finalizados.");
        $finish;
    end

endmodule
