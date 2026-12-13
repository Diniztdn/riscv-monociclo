`timescale 1ns/1ps
module pc (
    input wire clock,
    input wire reset,
    input wire enable,
    input wire [31:0] proximo_pc,
    output reg [31:0] pc_atual
);

    //Atualiza o PC na borda de subida do clock quando habilitado, ou zera no reset.
    always @(posedge clock or posedge reset) begin
        if (reset)
            pc_atual <= 32'b0;
        else if (enable)
            pc_atual <= proximo_pc;
    end

endmodule
