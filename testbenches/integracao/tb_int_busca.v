`timescale 1ns/1ps
module tb_int_busca;
    reg clk = 0, rst = 1;
    reg [1:0] pc_src = 0;
    reg [31:0] imm = 0, alu_res = 0;
    wire [31:0] pc, pc4, next_pc, instr;
    wire fault;
    integer erros = 0, testes = 0;

    pc u_pc (.clock(clk), .reset(rst), .enable(1'b1), .proximo_pc(next_pc), .pc_atual(pc));
    adder u_pc4 (.operando_a(pc), .operando_b(32'd4), .resultado(pc4));
    adder u_br (.operando_a(pc), .operando_b(imm), .resultado());
    mux3 u_npc (.entrada0(pc4), .entrada1(pc + imm), .entrada2({alu_res[31:1], 1'b0}), .selecao(pc_src), .resultado(next_pc));
    memoria_instrucoes u_imem (.endereco(pc), .instrucao(instr), .fault(fault));

    always #5 clk = ~clk;

    task check_pc(input [31:0] exp_pc, input [8*24-1:0] nome);
        begin
            testes = testes + 1;
            if (pc !== exp_pc) begin
                erros = erros + 1;
                $display("ERRO %0s: pc=0x%08h esperado=0x%08h", nome, pc, exp_pc);
            end
        end
    endtask

    initial begin
        @(posedge clk); @(negedge clk); rst = 0;
        check_pc(32'h00000000, "reset");
        pc_src = 2'b00; @(posedge clk); #1; check_pc(32'h00000004, "seq +4");
        @(negedge clk); pc_src = 2'b01; imm = 32'd12; @(posedge clk); #1; check_pc(32'h00000010, "desvio frente");
        @(negedge clk); pc_src = 2'b01; imm = -32'sd8; @(posedge clk); #1; check_pc(32'h00000008, "desvio tras");
        @(negedge clk); pc_src = 2'b10; alu_res = 32'h00000025; @(posedge clk); #1; check_pc(32'h00000024, "jalr & ~1");

        if (erros == 0) $display("TESTE OK: tb_int_busca (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_int_busca (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
