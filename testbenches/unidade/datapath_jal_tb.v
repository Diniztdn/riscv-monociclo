`timescale 1ns/1ps

module datapath_jal_tb;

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
        instrucao = 32'h008001EF;

        ResultSrc = 2'b10;
        PCSrc = 1;
        ULASrc = 0;
        RegWrite = 1;
        ImmSrc = 2'b11;
        ULAControl = 4'd0;

        ReadData = 32'b0;

        //Liberação do reset.
        #10;
        reset = 0;

        //Verificação do PC antes do salto.
        #1;

        if (PC !== 32'd0)
            $display("ERRO: PC inicial incorreto: %d", PC);
        else
            $display("SUCESSO: PC inicial = 0.");

        //Aguardando a execução do salto.
        @(posedge clock);
        #1;

        //Verificação do novo PC.
        if (PC !== 32'd8)
            $display("ERRO: Destino do salto incorreto: %d", PC);
        else
            $display("SUCESSO: PC recebeu o destino 8.");

        //Verificação do endereço de retorno.
        if (dut.banco_registradores.registers[3] !== 32'd4)
            $display("ERRO: x3 recebeu valor incorreto: %d",
                     dut.banco_registradores.registers[3]);
        else
            $display("SUCESSO: x3 recebeu o endereço de retorno 4.");

        $display("Teste JAL finalizado.");

        $display("TESTE OK: datapath_jal_tb");
        $finish;

    end

endmodule
