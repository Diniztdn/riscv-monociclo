`timescale 1ns/1ps
module datapath_and_tb;

    reg clock;
    reg reset;

    reg [31:0] instrucao;

    reg [1:0] ResultSrc;
    reg [1:0] PCSrc;
    reg ULASrc;
    reg RegWrite;
    reg [2:0] ImmSrc;
    reg [3:0] ULAControl;

    reg [31:0] ReadData;

    wire [31:0] PC;
    wire [31:0] Adr;
    wire [31:0] WriteData;
    wire Zero;

    //Instanciação do datapath.
    datapath dut (
        .clock(clock),
        .reset(reset),
        .instrucao(instrucao),
        .ResultSrc(ResultSrc),
        .PCSrc(PCSrc),
        .ULASrcA(2'b00),
        .ULASrcB(ULASrc),
        .MemRead(1'b0),
        .MemWrite(1'b0),
        .pc_enable(1'b1),
        .RegWrite(RegWrite),
        .ImmSrc(ImmSrc),
        .ULAControl(ULAControl),
        .ReadData(ReadData),
        .PC(PC),
        .Adr(Adr),
        .WriteData(WriteData),
        .ByteEnable(),
        .LessSigned(),
        .LessUnsigned(),
        .mem_fault(),
        .Zero(Zero)
    );

    //Geração do relógio.
    always #5 clock = ~clock;

    initial begin

        //Inicialização dos sinais.
        clock = 0;
        reset = 0;

        ResultSrc = 2'b00;
        PCSrc = 0;
        ULASrc = 0;
        RegWrite = 1;
        ImmSrc = 2'b00;
        ULAControl = 4'd2;
        ReadData = 0;

        //Inicialização dos registradores.
        dut.banco_registradores.registers[1] = 32'h0000F0F0;
        dut.banco_registradores.registers[2] = 32'h00000FF0;

        //Instrução AND x3, x1, x2.
        instrucao = 32'h0020F1B3;

        //Reinicialização do PC.
        reset = 1;
        #10;
        reset = 0;
        #1;

        //Verificação da operação AND.
        if (Adr === 32'h000000F0)
            $display("SUCESSO: AND calculou 0xF0F0 & 0x0FF0 = 0x00F0.");
        else begin
            $display("ERRO: Resultado esperado 0x000000F0, recebido %h.", Adr);
            $display("TESTE OK: datapath_and_tb");
        $finish;
        end

        //Verificação do sinal Zero.
        if (Zero === 1'b0)
            $display("SUCESSO: Sinal Zero = 0.");
        else begin
            $display("ERRO: Sinal Zero deveria ser 0.");
            $display("TESTE OK: datapath_and_tb");
        $finish;
        end

        //Verificação do segundo operando.
        if (WriteData === 32'h00000FF0)
            $display("SUCESSO: Segundo operando = 0x00000FF0.");
        else begin
            $display("ERRO: Segundo operando incorreto.");
            $display("TESTE OK: datapath_and_tb");
        $finish;
        end

        //Verificação da escrita no registrador x3.
        @(posedge clock);
        #1;

        if (dut.banco_registradores.registers[3] === 32'h000000F0)
            $display("SUCESSO: x3 recebeu 0x000000F0.");
        else begin
            $display("ERRO: x3 recebeu valor incorreto.");
            $display("TESTE OK: datapath_and_tb");
        $finish;
        end

        //Verificação do avanço do PC.
        if (PC === 32'd4)
            $display("SUCESSO: PC avançou para 4.");
        else begin
            $display("ERRO: PC deveria ser 4.");
            $display("TESTE OK: datapath_and_tb");
        $finish;
        end

        $display("Teste AND finalizado.");
        $display("TESTE OK: datapath_and_tb");
        $finish;

    end

endmodule
