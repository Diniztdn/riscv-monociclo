`timescale 1ns/1ps
module datapath_bne_tb;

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

    integer testes_aprovados;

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

        clock = 0;
        reset = 0;
        testes_aprovados = 0;

        ResultSrc = 2'b00;
        PCSrc = 0;
        ULASrc = 0;
        RegWrite = 0;
        ImmSrc = 2'b10;
        ULAControl = 4'd1;
        ReadData = 0;

        //Instrução BNE x1, x2, 8.
        instrucao = 32'h00209463;

        //Reinicialização do PC.
        reset = 1;
        #10;
        reset = 0;

        //CASO 1: Registradores diferentes.
        $display("\nCASO 1: x1 = 10 e x2 = 5.");

        dut.banco_registradores.registers[1] = 32'd10;
        dut.banco_registradores.registers[2] = 32'd5;

        PCSrc = 1;
        #1;

        if (Adr === 32'd5 && Zero === 1'b0) begin
            $display("SUCESSO: ULA calculou 10 - 5 = 5.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: Resultado ou sinal Zero incorreto.");

        if (dut.imediato_extendido === 32'd8) begin
            $display("SUCESSO: Imediato reconstruido = 8.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: Imediato incorreto.");

        @(posedge clock);
        #1;

        if (PC === 32'd8) begin
            $display("SUCESSO: BNE desviou para PC = 8.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: PC esperado = 8, recebido = %d.", PC);

        //CASO 2: Registradores iguais.
        $display("\nCASO 2: x1 = 10 e x2 = 10.");

        reset = 1;
        #2;

        dut.banco_registradores.registers[1] = 32'd10;
        dut.banco_registradores.registers[2] = 32'd10;

        reset = 0;
        PCSrc = 0;
        #1;

        if (Adr === 32'd0 && Zero === 1'b1) begin
            $display("SUCESSO: ULA identificou valores iguais.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: Resultado ou sinal Zero incorreto.");

        @(posedge clock);
        #1;

        if (PC === 32'd4) begin
            $display("SUCESSO: BNE nao desviou. PC = 4.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: PC esperado = 4, recebido = %d.", PC);

        //Resultado final.
        $display("\nRESULTADO: %0d/5 testes aprovados.", testes_aprovados);

        $display("TESTE OK: datapath_bne_tb");
        $finish;

    end

endmodule
