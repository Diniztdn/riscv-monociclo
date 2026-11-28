
module pc_tb;

    reg clock;
    reg reset;
    reg [31:0] proximo_pc;
    wire [31:0] pc_atual;

    //Instancia o Program Counter.
    pc dut (
        .clock(clock),
        .reset(reset),
        .proximo_pc(proximo_pc),
        .pc_atual(pc_atual)
    );

    //Geração do clock.
    always #5 clock = ~clock;

    initial begin
        clock = 0;
        reset = 0;
        proximo_pc = 0;

        //Teste 1: reset assíncrono.
        #2 reset = 1;
        #1;

        if (pc_atual !== 32'b0)
            $display("FALHA: Reset não zerou o PC.");
        else
            $display("SUCESSO: Reset zerou o PC.");

        //Desativa o reset.
        #2 reset = 0;

        //Teste 2: armazenamento do primeiro endereço.
        proximo_pc = 32'h00000004;

        @(posedge clock);
        #1;

        if (pc_atual !== 32'h00000004)
            $display("FALHA: Primeiro endereço não foi armazenado.");
        else
            $display("SUCESSO: Primeiro endereço armazenado.");

        //Teste 3: PC deve manter o valor sem nova borda.
        proximo_pc = 32'h00000008;
        #2;

        if (pc_atual !== 32'h00000004)
            $display("FALHA: PC não manteve o endereço.");
        else
            $display("SUCESSO: PC manteve o endereço.");

        //Teste 4: armazenamento do próximo endereço.
        @(posedge clock);
        #1;

        if (pc_atual !== 32'h00000008)
            $display("FALHA: Segundo endereço não foi armazenado.");
        else
            $display("SUCESSO: Segundo endereço armazenado.");

        //Teste 5: reset durante a operação.
        reset = 1;
        #1;

        if (pc_atual !== 32'b0)
            $display("FALHA: Reset durante operação não funcionou.");
        else
            $display("SUCESSO: Reset durante operação funcionou.");

        $display("Testes do PC finalizados.");
        $finish;
    end

endmodule
