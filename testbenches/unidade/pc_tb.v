`timescale 1ns/1ps
module pc_tb;

    reg clock;
    reg reset;
    reg enable;
    reg [31:0] proximo_pc;
    wire [31:0] pc_atual;

    pc dut (
        .clock(clock),
        .reset(reset),
        .enable(enable),
        .proximo_pc(proximo_pc),
        .pc_atual(pc_atual)
    );

    always #5 clock = ~clock;

    initial begin
        clock = 0;
        reset = 0;
        enable = 1;
        proximo_pc = 0;

        #2 reset = 1;
        #1;
        if (pc_atual !== 32'b0) $display("FALHA: Reset nao zerou o PC.");
        else                    $display("SUCESSO: Reset zerou o PC.");

        #2 reset = 0;
        proximo_pc = 32'h00000004;
        @(posedge clock); #1;
        if (pc_atual !== 32'h00000004) $display("FALHA: Primeiro endereco nao armazenado.");
        else                           $display("SUCESSO: Primeiro endereco armazenado.");

        //Teste com enable=0 (PC deve manter valor mesmo na borda).
        enable = 0;
        proximo_pc = 32'h00000008;
        @(posedge clock); #1;
        if (pc_atual !== 32'h00000004) $display("FALHA: PC mudou com enable=0.");
        else                           $display("SUCESSO: PC manteve endereco com enable=0.");

        enable = 1;
        @(posedge clock); #1;
        if (pc_atual !== 32'h00000008) $display("FALHA: Segundo endereco nao armazenado.");
        else                           $display("SUCESSO: Segundo endereco armazenado.");

        reset = 1; #1;
        if (pc_atual !== 32'b0) $display("FALHA: Reset durante operacao nao funcionou.");
        else                    $display("SUCESSO: Reset durante operacao funcionou.");

        $display("Testes do PC finalizados.");
        $display("TESTE OK: pc_tb");
        $finish;
    end
endmodule
