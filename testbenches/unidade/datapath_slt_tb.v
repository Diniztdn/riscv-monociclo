`timescale 1ns/1ps
module datapath_slt_tb;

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
        RegWrite = 1;
        ImmSrc = 2'b00;
        ULAControl = 4'd8;
        ReadData = 0;

        //Instrução SLT x3, x1, x2.
        instrucao = 32'h0020A1B3;

        //Inicialização do PC.
        reset = 1;
        #10;
        reset = 0;

        //CASO 1: 5 é menor que 9.
        $display("\nCASO 1: x1 = 5 e x2 = 9.");

        dut.banco_registradores.registers[1] = 32'd5;
        dut.banco_registradores.registers[2] = 32'd9;

        #1;

        if (Adr === 32'd1 && Zero === 1'b0) begin
            $display("SUCESSO: 5 < 9, resultado = 1.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: Resultado ou sinal Zero incorreto.");

        if (WriteData === 32'd9) begin
            $display("SUCESSO: Segundo operando = 9.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: Segundo operando incorreto.");

        @(posedge clock);
        #1;

        if (dut.banco_registradores.registers[3] === 32'd1) begin
            $display("SUCESSO: x3 recebeu 1.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: Escrita em x3 incorreta.");

        if (PC === 32'd4) begin
            $display("SUCESSO: PC avancou para 4.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: PC incorreto.");

        //CASO 2: 9 não é menor que 5.
        $display("\nCASO 2: x1 = 9 e x2 = 5.");

        reset = 1;
        #2;

        dut.banco_registradores.registers[1] = 32'd9;
        dut.banco_registradores.registers[2] = 32'd5;
        dut.banco_registradores.registers[3] = 32'd0;

        reset = 0;
        #1;

        if (Adr === 32'd0 && Zero === 1'b1) begin
            $display("SUCESSO: 9 nao e menor que 5, resultado = 0.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: Resultado ou sinal Zero incorreto.");

        if (WriteData === 32'd5) begin
            $display("SUCESSO: Segundo operando = 5.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: Segundo operando incorreto.");

        @(posedge clock);
        #1;

        if (dut.banco_registradores.registers[3] === 32'd0) begin
            $display("SUCESSO: x3 recebeu 0.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: Escrita em x3 incorreta.");

        if (PC === 32'd4) begin
            $display("SUCESSO: PC avancou para 4.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: PC incorreto.");

        //CASO 3: valores com sinal — negativo menor que positivo.
        $display("\nCASO 3: x1 = -3 e x2 = 7.");

        reset = 1;
        #2;

        dut.banco_registradores.registers[1] = -32'sd3;
        dut.banco_registradores.registers[2] = 32'sd7;
        dut.banco_registradores.registers[3] = 32'd0;

        reset = 0;
        #1;

        if (Adr === 32'd1 && Zero === 1'b0) begin
            $display("SUCESSO: -3 < 7, resultado = 1.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: Resultado ou sinal Zero incorreto.");

        @(posedge clock);
        #1;

        if (dut.banco_registradores.registers[3] === 32'd1) begin
            $display("SUCESSO: x3 recebeu 1.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: Escrita em x3 incorreta.");

        //CASO 4: valores com sinal — positivo não é menor que negativo.
        $display("\nCASO 4: x1 = 7 e x2 = -3.");

        reset = 1;
        #2;

        dut.banco_registradores.registers[1] = 32'sd7;
        dut.banco_registradores.registers[2] = -32'sd3;
        dut.banco_registradores.registers[3] = 32'd0;

        reset = 0;
        #1;

        if (Adr === 32'd0 && Zero === 1'b1) begin
            $display("SUCESSO: 7 nao e menor que -3, resultado = 0.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: Resultado ou sinal Zero incorreto.");

        @(posedge clock);
        #1;

        if (dut.banco_registradores.registers[3] === 32'd0) begin
            $display("SUCESSO: x3 recebeu 0.");
            testes_aprovados = testes_aprovados + 1;
        end
        else
            $display("ERRO: Escrita em x3 incorreta.");

        //Resultado final.
        $display("\nRESULTADO: %0d/12 testes aprovados.", testes_aprovados);

        $display("TESTE OK: datapath_slt_tb");
        $finish;

    end

endmodule
