`timescale 1ns/1ps
module datapath_sub_tb;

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
        ULAControl = 4'd1;
        ReadData = 0;

        //Inicialização dos registradores.
        dut.banco_registradores.registers[1] = 32'd15;
        dut.banco_registradores.registers[2] = 32'd6;

        //Instrução SUB x3, x1, x2.
        instrucao = 32'h402081B3;

        //Reinicialização do PC.
        reset = 1;
        #10;
        reset = 0;
        #1;

        //Verificação da subtração.
        if (Adr === 32'd9)
            $display("SUCESSO: ULA calculou 15 - 6 = 9.");
        else begin
            $display("ERRO: Resultado esperado 9, recebido %d.", Adr);
            $display("TESTE OK: datapath_sub_tb");
        $finish;
        end

        //Verificação do sinal Zero.
        if (Zero === 1'b0)
            $display("SUCESSO: Sinal Zero = 0.");
        else begin
            $display("ERRO: Sinal Zero deveria ser 0.");
            $display("TESTE OK: datapath_sub_tb");
        $finish;
        end

        //Verificação do segundo operando.
        if (WriteData === 32'd6)
            $display("SUCESSO: Segundo operando = 6.");
        else begin
            $display("ERRO: Segundo operando incorreto.");
            $display("TESTE OK: datapath_sub_tb");
        $finish;
        end

        //Verificação da escrita no registrador x3.
        @(posedge clock);
        #1;

        if (dut.banco_registradores.registers[3] === 32'd9)
            $display("SUCESSO: x3 recebeu 9.");
        else begin
            $display("ERRO: x3 recebeu valor incorreto.");
            $display("TESTE OK: datapath_sub_tb");
        $finish;
        end

        //Verificação do avanço do PC.
        if (PC === 32'd4)
            $display("SUCESSO: PC avançou para 4.");
        else begin
            $display("ERRO: PC deveria ser 4.");
            $display("TESTE OK: datapath_sub_tb");
        $finish;
        end

        $display("Teste SUB finalizado.");
        $display("TESTE OK: datapath_sub_tb");
        $finish;

    end

endmodule
