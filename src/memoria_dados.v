`timescale 1ns/1ps
module memoria_dados(
    input wire clock,
    input wire MemWrite,
    input wire [3:0] ByteEnable,

    input wire [31:0] Adr,
    input wire [31:0] WriteData,

    output wire [31:0] ReadData
);

    //Memória com 2048 palavras de 32 bits (8 KB).
    reg [31:0] memoria [0:2047];

    wire [10:0] word_idx = Adr[12:2];

    //Escrita sincronizada com o clock por máscara de bytes (sb, sh, sw).
    always @(posedge clock) begin
        if (MemWrite) begin
            if (ByteEnable[0]) memoria[word_idx][7:0]   <= WriteData[7:0];
            if (ByteEnable[1]) memoria[word_idx][15:8]  <= WriteData[15:8];
            if (ByteEnable[2]) memoria[word_idx][23:16] <= WriteData[23:16];
            if (ByteEnable[3]) memoria[word_idx][31:24] <= WriteData[31:24];
        end
    end

    //Leitura combinacional.
    assign ReadData = memoria[word_idx];

endmodule
