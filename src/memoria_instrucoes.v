
module memoria_instrucoes(
    input wire [31:0] endereco,
    output wire [31:0] instrucao
);

    //Memória com 256 instruções de 32 bits.
    reg [31:0] memoria [0:255];

    integer i;
    integer fd;
    integer idx;
    reg [8*128-1:0] linha;
    reg [31:0] valor;

    //Inicialização das posições da memória.
    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            memoria[i] = 32'h00000013;
        end

        //Carregamento do programa linha a linha sem warning de tamanho fixo.
        fd = $fopen("programa.txt", "r");
        if (fd != 0) begin
            idx = 0;
            while (!$feof(fd) && idx < 256) begin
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

    //Leitura combinacional da instrução.
    assign instrucao = memoria[endereco[9:2]];

endmodule
