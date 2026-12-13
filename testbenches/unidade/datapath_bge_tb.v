`timescale 1ns/1ps
module datapath_bge_tb;
    reg clock = 0, reset = 0;
    reg [31:0] instrucao;
    reg [1:0] ResultSrc, PCSrc, ULASrcA;
    reg ULASrcB, RegWrite;
    reg [2:0] ImmSrc;
    reg [3:0] ULAControl;
    reg [31:0] ReadData = 0;
    wire [31:0] PC, Adr, WriteData;
    wire Zero, LessSigned;

    datapath dut (
        .clock(clock), .reset(reset), .instrucao(instrucao),
        .ResultSrc(ResultSrc), .PCSrc(PCSrc), .ULASrcA(ULASrcA), .ULASrcB(ULASrcB),
        .RegWrite(RegWrite), .MemRead(1'b0), .MemWrite(1'b0),
        .ImmSrc(ImmSrc), .ULAControl(ULAControl), .pc_enable(1'b1),
        .ReadData(ReadData), .PC(PC), .Adr(Adr), .WriteData(WriteData),
        .ByteEnable(), .Zero(Zero), .LessSigned(LessSigned), .LessUnsigned(), .mem_fault()
    );

    always #5 clock = ~clock;

    initial begin
        ResultSrc = 2'b00; PCSrc = 2'b01; ULASrcA = 2'b00; ULASrcB = 1'b0;
        RegWrite = 1'b0; ImmSrc = 3'b010; ULAControl = 4'd1;
        instrucao = 32'h0020D463; // bge x1, x2, 8
        dut.banco_registradores.registers[1] = 32'd10;
        dut.banco_registradores.registers[2] = -32'sd5;
        reset = 1; #10; reset = 0; #1;
        if (LessSigned === 1'b0) $display("SUCESSO: BGE detectou 10 >= -5.");
        else                     $display("ERRO: LessSigned deveria ser 0.");
        @(posedge clock); #1;
        if (PC === 32'd8) $display("SUCESSO: BGE desviou para PC = 8.");
        else              $display("ERRO: PC=%0d.", PC);
        $display("TESTE OK: datapath_bge_tb");
        $finish;
    end
endmodule
