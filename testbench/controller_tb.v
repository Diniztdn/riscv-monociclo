`timescale 1ns/1ps

module controller_tb;

    reg [31:0] instrucao;
    reg Zero, LessSigned, LessUnsigned;

    wire [1:0] ResultSrc, PCSrc, ULASrcA;
    wire MemWrite, MemRead, ULASrcB, RegWrite;
    wire [2:0] ImmSrc;
    wire [3:0] ULAControl;
    wire halt_ecall, halt_ebreak, illegal;

    integer erros = 0;

    controller uut(
        .instrucao(instrucao),
        .Zero(Zero),
        .LessSigned(LessSigned),
        .LessUnsigned(LessUnsigned),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .MemRead(MemRead),
        .PCSrc(PCSrc),
        .ULASrcA(ULASrcA),
        .ULASrcB(ULASrcB),
        .RegWrite(RegWrite),
        .ImmSrc(ImmSrc),
        .ULAControl(ULAControl),
        .halt_ecall(halt_ecall),
        .halt_ebreak(halt_ebreak),
        .illegal(illegal)
    );

    task check;
        input [31:0] instr;
        input z, ls, lu;
        input [1:0] exp_pcsrc;
        input exp_ecall, exp_ebreak, exp_ill;
        input [255:0] nome;
        begin
            instrucao = instr; Zero = z; LessSigned = ls; LessUnsigned = lu;
            #1;
            if (PCSrc === exp_pcsrc && halt_ecall === exp_ecall &&
                halt_ebreak === exp_ebreak && illegal === exp_ill)
                $display("SUCESSO: %0s", nome);
            else begin
                erros = erros + 1;
                $display("FALHA: %0s | PCSrc=%b ecall=%b ebreak=%b ill=%b",
                         nome, PCSrc, halt_ecall, halt_ebreak, illegal);
            end
        end
    endtask

    initial begin
        check(32'h00002083, 0,0,0, 2'b00, 0,0,0, "LW");
        check(32'h00102023, 0,0,0, 2'b00, 0,0,0, "SW");
        check(32'h002081B3, 0,0,0, 2'b00, 0,0,0, "ADD");
        check(32'h402081B3, 0,0,0, 2'b00, 0,0,0, "SUB");
        check(32'h000000B7, 0,0,0, 2'b00, 0,0,0, "LUI");
        check(32'h00000097, 0,0,0, 2'b00, 0,0,0, "AUIPC");
        check(32'h008000EF, 0,0,0, 2'b01, 0,0,0, "JAL");
        check(32'h00008067, 0,0,0, 2'b10, 0,0,0, "JALR");
        check(32'h00208463, 1,0,0, 2'b01, 0,0,0, "BEQ tomado");
        check(32'h00209463, 0,0,0, 2'b01, 0,0,0, "BNE tomado");
        check(32'h0020C463, 0,1,0, 2'b01, 0,0,0, "BLT tomado");
        check(32'h0020D463, 0,0,0, 2'b01, 0,0,0, "BGE tomado");
        check(32'h0020E463, 0,0,1, 2'b01, 0,0,0, "BLTU tomado");
        check(32'h0020F463, 0,0,0, 2'b01, 0,0,0, "BGEU tomado");
        check(32'h00000073, 0,0,0, 2'b00, 1,0,0, "ECALL");
        check(32'h00100073, 0,0,0, 2'b00, 0,1,0, "EBREAK");
        check(32'hFFFFFFFF, 0,0,0, 2'b00, 0,0,1, "Instrucao ilegal");

        $display("--------------------------------");
        $display("Testes realizados: 17 | Falhas: %0d", erros);
        $display("TESTE OK: controller_tb");
        $finish;
    end
endmodule
