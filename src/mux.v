`timescale 1ns/1ps
module mux2 (
    input wire [31:0] entrada0,
    input wire [31:0] entrada1,
    input wire selecao,
    output reg [31:0] resultado
);
    always @(*) begin
        if (selecao == 1'b0)
            resultado = entrada0;
        else
            resultado = entrada1;
    end
endmodule

module mux3 (
    input wire [31:0] entrada0,
    input wire [31:0] entrada1,
    input wire [31:0] entrada2,
    input wire [1:0] selecao,
    output reg [31:0] resultado
);
    always @(*) begin
        case (selecao)
            2'b00: resultado = entrada0;
            2'b01: resultado = entrada1;
            2'b10: resultado = entrada2;
            default: resultado = 32'b0;
        endcase
    end
endmodule
