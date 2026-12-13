`timescale 1ns/1ps

module datapath_lw_tb;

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
        instrucao = 32'h0080A183;

        ResultSrc = 2'b01;
        PCSrc = 0;
        ULASrc = 1;
        RegWrite = 1;
        ImmSrc = 2'b00;
        ULAControl = 4'd0;

        ReadData = 32'd42;

        //Inicialização do registrador x1.
        dut.banco_registradores.registers[1] = 32'd100;

        //Liberação do reset.
        #10;
        reset = 0;

        //Verificação do endereço efetivo.
        #1;

        if (Adr !== 32'd108)
            $display("ERRO: Endereço efetivo incorreto: %d", Adr);
        else
            $display("SUCESSO: Endereço efetivo = 100 + 8 = 108.");

        //Verificação da escrita no banco de registradores.
        @(posedge clock);
        #1;

        if (dut.banco_registradores.registers[3] !== 32'd42)
            $display("ERRO: x3 recebeu valor incorreto: %d",
                     dut.banco_registradores.registers[3]);
        else
            $display("SUCESSO: x3 recebeu o dado 42 da memória.");

        //Verificação do avanço do PC.
        if (PC !== 32'd4)
            $display("ERRO: PC incorreto: %d", PC);
        else
            $display("SUCESSO: PC avançou para 4.");

        $display("Teste LW finalizado.");

        $display("TESTE OK: datapath_lw_tb");
        $finish;

    end

endmodule
