`timescale 1ns/1ps
module adder (
    input wire [31:0] operando_a,
    input wire [31:0] operando_b,
    output wire [31:0] resultado
);
    assign resultado = operando_a + operando_b;
endmodule
