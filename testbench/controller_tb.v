`timescale 1ns/1ps

module controller_tb;

    reg [6:0] op;
    reg [2:0] funct3;
    reg funct7b5;
    reg Zero;

    wire [1:0] ResultSrc;
    wire MemWrite, PCSrc, ULASrc;
    wire RegWrite, Jump;
    wire [1:0] ImmSrc;
    wire [2:0] ULAControl;

    wire [11:0] obtido;

    integer erros;

    controller uut(
        .op(op),
        .funct3(funct3),
        .funct7b5(funct7b5),
        .Zero(Zero),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .PCSrc(PCSrc),
        .ULASrc(ULASrc),
        .RegWrite(RegWrite),
        .Jump(Jump),
        .ImmSrc(ImmSrc),
        .ULAControl(ULAControl)
    );

    assign obtido = {
        ResultSrc, MemWrite, PCSrc, ULASrc,
        RegWrite, Jump, ImmSrc, ULAControl
    };

    task check_result;
        input [6:0] opcode;
        input [2:0] f3;
        input f7;
        input z;
        input [11:0] esperado;

        begin
            op = opcode;
            funct3 = f3;
            funct7b5 = f7;
            Zero = z;

            #1;

            if (obtido === esperado)
                $display("SUCESSO: opcode=%b | controles=%b", op, obtido);
            else begin
                erros = erros + 1;
                $display("FALHA: opcode=%b", op);
                $display("  Obtido:   %b", obtido);
                $display("  Esperado: %b", esperado);
            end
        end
    endtask

    initial begin
        erros = 0;

        //LW.
        check_result(7'b0000011, 3'b010, 0, 0,
            {2'b01, 1'b0, 1'b0, 1'b1, 1'b1,
             1'b0, 2'b00, 3'b000});

        //SW.
        check_result(7'b0100011, 3'b010, 0, 0,
            {2'b00, 1'b1, 1'b0, 1'b1, 1'b0,
             1'b0, 2'b01, 3'b000});

        //ADD.
        check_result(7'b0110011, 3'b000, 0, 0,
            {2'b00, 1'b0, 1'b0, 1'b0, 1'b1,
             1'b0, 2'b00, 3'b000});

        //SUB.
        check_result(7'b0110011, 3'b000, 1, 0,
            {2'b00, 1'b0, 1'b0, 1'b0, 1'b1,
             1'b0, 2'b00, 3'b001});

        //SLT.
        check_result(7'b0110011, 3'b010, 0, 0,
            {2'b00, 1'b0, 1'b0, 1'b0, 1'b1,
             1'b0, 2'b00, 3'b101});

        //AND.
        check_result(7'b0110011, 3'b111, 0, 0,
            {2'b00, 1'b0, 1'b0, 1'b0, 1'b1,
             1'b0, 2'b00, 3'b010});

        //OR.
        check_result(7'b0110011, 3'b110, 0, 0,
            {2'b00, 1'b0, 1'b0, 1'b0, 1'b1,
             1'b0, 2'b00, 3'b011});

        //ADDI.
        check_result(7'b0010011, 3'b000, 0, 0,
            {2'b00, 1'b0, 1'b0, 1'b1, 1'b1,
             1'b0, 2'b00, 3'b000});

        //ANDI.
        check_result(7'b0010011, 3'b111, 0, 0,
            {2'b00, 1'b0, 1'b0, 1'b1, 1'b1,
             1'b0, 2'b00, 3'b010});

        //ORI.
        check_result(7'b0010011, 3'b110, 0, 0,
            {2'b00, 1'b0, 1'b0, 1'b1, 1'b1,
             1'b0, 2'b00, 3'b011});

        //SLTI.
        check_result(7'b0010011, 3'b010, 0, 0,
            {2'b00, 1'b0, 1'b0, 1'b1, 1'b1,
             1'b0, 2'b00, 3'b101});

        //BEQ: registradores diferentes.
        check_result(7'b1100011, 3'b000, 0, 0,
            {2'b00, 1'b0, 1'b0, 1'b0, 1'b0,
             1'b0, 2'b10, 3'b001});

        //BEQ: registradores iguais.
        check_result(7'b1100011, 3'b000, 0, 1,
            {2'b00, 1'b0, 1'b1, 1'b0, 1'b0,
             1'b0, 2'b10, 3'b001});

        //BNE: registradores diferentes (Zero = 0 -> desvia).
        check_result(7'b1100011, 3'b001, 0, 0,
            {2'b00, 1'b0, 1'b1, 1'b0, 1'b0,
             1'b0, 2'b10, 3'b001});

        //BNE: registradores iguais (Zero = 1 -> não desvia).
        check_result(7'b1100011, 3'b001, 0, 1,
            {2'b00, 1'b0, 1'b0, 1'b0, 1'b0,
             1'b0, 2'b10, 3'b001});

        //JAL.
        check_result(7'b1101111, 3'b000, 0, 0,
            {2'b10, 1'b0, 1'b1, 1'b0, 1'b1,
             1'b1, 2'b11, 3'b000});

        $display("--------------------------------");
        $display("Testes realizados: 16");
        $display("Falhas: %0d", erros);

        if (erros == 0)
            $display("Todos os testes passaram.");
        else
            $display("Existem testes com falha.");

        $finish;
    end

endmodule
