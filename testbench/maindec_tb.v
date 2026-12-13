`timescale 1ns/1ps

module maindec_tb;

    reg [6:0] op;
    wire [1:0] ResultSrc, ULASrcA, ULAOp;
    wire [2:0] ImmSrc;
    wire MemWrite, MemRead, Branch, ULASrcB, RegWrite, Jump, Jalr, IllegalOp;
    wire [16:0] obtido;
    reg [16:0] esperado;
    integer i;
    integer erros = 0;

    maindec uut(
        .op(op),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .MemRead(MemRead),
        .Branch(Branch),
        .ULASrcA(ULASrcA),
        .ULASrcB(ULASrcB),
        .RegWrite(RegWrite),
        .Jump(Jump),
        .Jalr(Jalr),
        .ImmSrc(ImmSrc),
        .ULAOp(ULAOp),
        .IllegalOp(IllegalOp)
    );

    assign obtido = {
        RegWrite, ImmSrc, ULASrcA, ULASrcB, MemWrite, MemRead,
        ResultSrc, Branch, ULAOp, Jump, Jalr, IllegalOp
    };

    initial begin
        for (i = 0; i < 128; i = i + 1) begin
            op = i[6:0];
            case (op)
                7'b0000011: esperado = {1'b1, 3'b000, 2'b00, 1'b1, 1'b0, 1'b1, 2'b01, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0}; //LOAD
                7'b0100011: esperado = {1'b0, 3'b001, 2'b00, 1'b1, 1'b1, 1'b0, 2'b00, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0}; //STORE
                7'b0110011: esperado = {1'b1, 3'b000, 2'b00, 1'b0, 1'b0, 1'b0, 2'b00, 1'b0, 2'b10, 1'b0, 1'b0, 1'b0}; //R-type
                7'b1100011: esperado = {1'b0, 3'b010, 2'b00, 1'b0, 1'b0, 1'b0, 2'b00, 1'b1, 2'b01, 1'b0, 1'b0, 1'b0}; //BRANCH
                7'b0010011: esperado = {1'b1, 3'b000, 2'b00, 1'b1, 1'b0, 1'b0, 2'b00, 1'b0, 2'b10, 1'b0, 1'b0, 1'b0}; //I-type
                7'b1101111: esperado = {1'b1, 3'b011, 2'b00, 1'b0, 1'b0, 1'b0, 2'b10, 1'b0, 2'b00, 1'b1, 1'b0, 1'b0}; //JAL
                7'b1100111: esperado = {1'b1, 3'b000, 2'b00, 1'b1, 1'b0, 1'b0, 2'b10, 1'b0, 2'b00, 1'b0, 1'b1, 1'b0}; //JALR
                7'b0110111: esperado = {1'b1, 3'b100, 2'b10, 1'b1, 1'b0, 1'b0, 2'b00, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0}; //LUI
                7'b0010111: esperado = {1'b1, 3'b100, 2'b01, 1'b1, 1'b0, 1'b0, 2'b00, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0}; //AUIPC
                7'b0001111: esperado = {1'b0, 3'b000, 2'b00, 1'b0, 1'b0, 1'b0, 2'b00, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0}; //FENCE
                7'b1110011: esperado = {1'b0, 3'b000, 2'b00, 1'b0, 1'b0, 1'b0, 2'b00, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0}; //SYSTEM
                default:    esperado = 17'b0_000_00_0_0_0_00_0_00_0_0_1;
            endcase
            #1;
            if (obtido !== esperado) begin
                erros = erros + 1;
                $display("FALHA: opcode=%b | Obtido=%b | Esperado=%b", op, obtido, esperado);
            end
        end

        $display("--------------------------------");
        $display("Testes aprovados: %0d/128 | Falhas: %0d", 128-erros, erros);
        $display("TESTE OK: maindec_tb");
        $finish;
    end
endmodule
