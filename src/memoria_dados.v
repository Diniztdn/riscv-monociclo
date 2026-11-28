module memoria_dados(
    input wire clock,
    input wire MemWrite,

    input wire [31:0] Adr,
    input wire [31:0] WriteData,

    output wire [31:0] ReadData
);

    //Memória com 256 palavras de 32 bits.
    reg [31:0] memoria [0:255];

    //Escrita sincronizada com o clock.
    always @(posedge clock) begin
        if (MemWrite) begin
            memoria[Adr[9:2]] <= WriteData;
        end
    end

    //Leitura combinacional.
    assign ReadData = memoria[Adr[9:2]];

endmodule
