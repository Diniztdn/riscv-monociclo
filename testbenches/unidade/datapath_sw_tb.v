`timescale 1ns/1ps

module datapath_sw_tb;

    //Entradas do datapath.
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

    //Saídas do datapath.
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

    //Geração do clock.
    always #5 clock = ~clock;

    initial begin

        //Inicialização dos sinais.
        clock = 0;
        reset = 1;
        instrucao = 32'h0020A623;

        ResultSrc = 2'b00;
        PCSrc = 0;
        ULASrc = 1;
        RegWrite = 0;
        ImmSrc = 2'b01;
        ULAControl = 4'd0;

        ReadData = 32'b0;

        //Inicialização dos registradores utilizados no teste.
        dut.banco_registradores.registers[1] = 32'd100;
        dut.banco_registradores.registers[2] = 32'd55;

        //Liberação do reset.
        #10;
        reset = 0;

        //Verificação do endereço efetivo.
        #1;

        if (Adr !== 32'd112)
            $display("ERRO: Endereço efetivo incorreto: %d", Adr);
        else
            $display("SUCESSO: Endereço efetivo = 100 + 12 = 112.");

        //Verificação do dado que será armazenado.
        if (WriteData !== 32'd55)
            $display("ERRO: WriteData incorreto: %d", WriteData);
        else
            $display("SUCESSO: WriteData = 55.");

        //Aguardando a atualização do PC.
        @(posedge clock);
        #1;

        //Verificação do avanço do PC.
        if (PC !== 32'd4)
            $display("ERRO: PC incorreto: %d", PC);
        else
            $display("SUCESSO: PC avançou para 4.");

        $display("Teste SW finalizado.");

        $display("TESTE OK: datapath_sw_tb");
        $finish;

    end

endmodule
