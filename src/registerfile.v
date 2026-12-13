`timescale 1ns/1ps
module registerfile(
    input wire clk,
    input wire we3,
    input wire [4:0] a1,
    input wire [4:0] a2,
    input wire [4:0] a3,
    input wire [31:0] wd3,
    output wire [31:0] rd1,
    output wire [31:0] rd2
);
    reg [31:0] registers [0:31];

    assign rd1 = (a1 == 5'd0) ? 32'b0 : registers[a1];
    assign rd2 = (a2 == 5'd0) ? 32'b0 : registers[a2];

    always @(posedge clk) begin
        if (we3 && (a3 != 5'd0)) begin
            registers[a3] <= wd3;
        end
    end
endmodule
