`timescale 1ns/1ps
module tb_int_regfile_alu;
    reg clk = 0, we = 0;
    reg [4:0] rs1 = 0, rs2 = 0, rd = 0;
    reg [3:0] alu_op = 0;
    wire [31:0] rd1, rd2, res;
    wire zero, ls, lu;
    integer erros = 0, testes = 0;

    registerfile u_rf (.clk(clk), .we3(we), .a1(rs1), .a2(rs2), .a3(rd), .wd3(res), .rd1(rd1), .rd2(rd2));
    ula u_alu (.A(rd1), .B(rd2), .ULAControl(alu_op), .Result(res), .Zero(zero), .LessSigned(ls), .LessUnsigned(lu));

    always #5 clk = ~clk;

    task check(input [31:0] exp, input [8*24-1:0] nome);
        begin
            testes = testes + 1;
            if (u_rf.registers[rd] !== exp) begin
                erros = erros + 1;
                $display("ERRO %0s: obtido=0x%08h esperado=0x%08h", nome, u_rf.registers[rd], exp);
            end
        end
    endtask

    initial begin
        u_rf.registers[1] = 32'd15;
        u_rf.registers[2] = 32'd5;
        u_rf.registers[3] = -32'sd16;

        // add x4, x1, x2 -> 20
        @(negedge clk); rs1=1; rs2=2; rd=4; alu_op=4'd0; we=1;
        @(posedge clk); #1; check(32'd20, "add");
        // sub x5, x4, x2 -> 15
        @(negedge clk); rs1=4; rs2=2; rd=5; alu_op=4'd1; we=1;
        @(posedge clk); #1; check(32'd15, "sub");
        // sll x6, x2, x1 (5 << 15)
        @(negedge clk); rs1=2; rs2=1; rd=6; alu_op=4'd5; we=1;
        @(posedge clk); #1; check(32'd5 << 15, "sll");
        // sra x7, x3, x2 (-16 >>> 5 = -1)
        @(negedge clk); rs1=3; rs2=2; rd=7; alu_op=4'd7; we=1;
        @(posedge clk); #1; check(32'hFFFFFFFF, "sra");

        if (erros == 0) $display("TESTE OK: tb_int_regfile_alu (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_int_regfile_alu (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
