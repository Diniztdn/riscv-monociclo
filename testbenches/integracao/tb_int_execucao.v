`timescale 1ns/1ps
module tb_int_execucao;
    reg clk = 0;
    reg [31:0] instr;
    wire [1:0] ResultSrc, PCSrc, ULASrcA;
    wire MemWrite, MemRead, ULASrcB, RegWrite, halt_ecall, halt_ebreak, illegal;
    wire [2:0] ImmSrc;
    wire [3:0] ULAControl;
    wire [31:0] imm, rd1, rd2, alu_a, alu_b, alu_res, wd;
    wire zero, ls, lu;
    integer erros = 0, testes = 0;

    controller u_ctrl (
        .instrucao(instr), .Zero(zero), .LessSigned(ls), .LessUnsigned(lu),
        .ResultSrc(ResultSrc), .MemWrite(MemWrite), .MemRead(MemRead), .PCSrc(PCSrc),
        .ULASrcA(ULASrcA), .ULASrcB(ULASrcB), .RegWrite(RegWrite), .ImmSrc(ImmSrc),
        .ULAControl(ULAControl), .halt_ecall(halt_ecall), .halt_ebreak(halt_ebreak), .illegal(illegal)
    );
    extend u_ext (.instr(instr[31:7]), .immsrc(ImmSrc), .immext(imm));
    registerfile u_rf (.clk(clk), .we3(RegWrite & ~illegal), .a1(instr[19:15]), .a2(instr[24:20]), .a3(instr[11:7]), .wd3(wd), .rd1(rd1), .rd2(rd2));
    mux3 u_muxa (.entrada0(rd1), .entrada1(32'h00000100), .entrada2(32'b0), .selecao(ULASrcA), .resultado(alu_a));
    mux2 u_muxb (.entrada0(rd2), .entrada1(imm), .selecao(ULASrcB), .resultado(alu_b));
    ula u_alu (.A(alu_a), .B(alu_b), .ULAControl(ULAControl), .Result(alu_res), .Zero(zero), .LessSigned(ls), .LessUnsigned(lu));
    mux3 u_wb (.entrada0(alu_res), .entrada1(32'b0), .entrada2(32'h00000104), .selecao(ResultSrc), .resultado(wd));

    always #5 clk = ~clk;

    task exec_check(input [31:0] inst, input [4:0] rd, input [31:0] exp, input [8*24-1:0] nome);
        begin
            @(negedge clk); instr = inst;
            @(posedge clk); #1;
            testes = testes + 1;
            if (u_rf.registers[rd] !== exp) begin
                erros = erros + 1;
                $display("ERRO %0s: x%0d=0x%08h esperado=0x%08h", nome, rd, u_rf.registers[rd], exp);
            end
        end
    endtask

    initial begin
        exec_check(32'h00A00093, 1, 32'd10,         "addi x1,x0,10");
        exec_check(32'h00508113, 2, 32'd15,         "addi x2,x1,5");
        exec_check(32'h002081B3, 3, 32'd25,         "add x3,x1,x2");
        exec_check(32'h12345237, 4, 32'h12345000,   "lui x4,0x12345");
        exec_check(32'h00001297, 5, 32'h00001100,   "auipc x5,1 (pc=0x100)");

        if (erros == 0) $display("TESTE OK: tb_int_execucao (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_int_execucao (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
