`timescale 1ns/1ps
module tb_int_memoria;
    reg clk = 0, rst = 1;
    reg [31:0] instr;
    reg [1:0] PCSrc = 0, ULASrcA = 0;
    reg ULASrcB = 1, RegWrite = 0, MemRead = 0, MemWrite = 0;
    reg [2:0] ImmSrc = 0;
    reg [3:0] ULAControl = 0;
    wire [31:0] ReadData, PC, Adr, WriteData;
    wire [3:0] ByteEnable;
    wire Zero, ls, lu, mem_fault;
    integer erros = 0, testes = 0;

    datapath u_dp (
        .clock(clk), .reset(rst), .instrucao(instr),
        .ResultSrc(2'b01), .PCSrc(PCSrc), .ULASrcA(ULASrcA), .ULASrcB(ULASrcB),
        .RegWrite(RegWrite), .MemRead(MemRead), .MemWrite(MemWrite),
        .ImmSrc(ImmSrc), .ULAControl(ULAControl), .pc_enable(1'b0),
        .ReadData(ReadData), .PC(PC), .Adr(Adr), .WriteData(WriteData),
        .ByteEnable(ByteEnable), .Zero(Zero), .LessSigned(ls), .LessUnsigned(lu), .mem_fault(mem_fault)
    );
    memoria_dados u_dmem (.clock(clk), .MemWrite(MemWrite & ~mem_fault), .ByteEnable(ByteEnable), .Adr(Adr), .WriteData(WriteData), .ReadData(ReadData));

    always #5 clk = ~clk;

    task check_reg(input [4:0] r, input [31:0] exp, input [8*24-1:0] nome);
        begin
            testes = testes + 1;
            if (u_dp.banco_registradores.registers[r] !== exp) begin
                erros = erros + 1;
                $display("ERRO %0s: x%0d=0x%08h esperado=0x%08h", nome, r, u_dp.banco_registradores.registers[r], exp);
            end
        end
    endtask

    initial begin
        @(posedge clk); @(negedge clk); rst = 0;
        u_dp.banco_registradores.registers[1] = 32'h00002000;
        u_dp.banco_registradores.registers[2] = 32'h11223344;
        u_dp.banco_registradores.registers[3] = 32'h00000080;

        // sw x2, 0(x1)
        @(negedge clk); instr = 32'h0020A023; ImmSrc=3'b001; MemWrite=1; MemRead=0; RegWrite=0;
        @(posedge clk); #1; MemWrite=0;
        // lbu x4, 0(x1) -> 0x44
        @(negedge clk); instr = 32'h0000C203; ImmSrc=3'b000; MemRead=1; RegWrite=1;
        @(posedge clk); #1; check_reg(4, 32'h00000044, "lbu offset 0");
        // sb x3, 4(x1) -> 0x80
        @(negedge clk); instr = 32'h00308223; ImmSrc=3'b001; MemWrite=1; MemRead=0; RegWrite=0;
        @(posedge clk); #1; MemWrite=0;
        // lb x5, 4(x1) -> -128 (0xFFFFFF80)
        @(negedge clk); instr = 32'h00408283; ImmSrc=3'b000; MemRead=1; RegWrite=1;
        @(posedge clk); #1; check_reg(5, 32'hFFFFFF80, "lb sinal");
        // sw desalinhado em 0x2002 -> mem_fault=1
        @(negedge clk); instr = 32'h0020A123; ImmSrc=3'b001; MemWrite=1; MemRead=0; RegWrite=0; #1;
        testes = testes + 1;
        if (mem_fault !== 1'b1) begin erros = erros + 1; $display("ERRO fault desalinhado"); end

        if (erros == 0) $display("TESTE OK: tb_int_memoria (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_int_memoria (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
