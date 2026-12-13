`timescale 1ns/1ps
module memoria_instrucoes(
    input wire [31:0] endereco,
    output wire [31:0] instrucao,
    output wire fault
);

    //Memória com 2048 instruções de 32 bits (0x0000 a 0x1FFC).
    reg [31:0] memoria [0:2047];

    integer i;
    integer fd;
    integer idx;
    reg [8*128-1:0] linha;
    reg [31:0] valor;

    //Inicialização das posições da memória.
    initial begin
        for (i = 0; i < 2048; i = i + 1) begin
            memoria[i] = 32'h00000013;
        end

        //Carregamento do programa linha a linha sem warning de tamanho fixo.
        fd = $fopen("programa.txt", "r");
        if (fd != 0) begin
            idx = 0;
            while (!$feof(fd) && idx < 2048) begin
                if ($fgets(linha, fd) != 0) begin
                    if ($sscanf(linha, "%h", valor) == 1) begin
                        memoria[idx] = valor;
                        idx = idx + 1;
                    end
                end
            end
            $fclose(fd);
        end
    end

    assign fault     = (endereco > 32'h00001FFC) || (endereco[1:0] != 2'b00);
    assign instrucao = fault ? 32'h00000000 : memoria[endereco[12:2]];

endmodule
