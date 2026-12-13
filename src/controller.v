`timescale 1ns/1ps
module controller(
    input wire [31:0] instrucao,
    input wire Zero,
    input wire LessSigned,
    input wire LessUnsigned,

    output wire [1:0] ResultSrc,
    output wire MemWrite,
    output wire MemRead,
    output wire [1:0] PCSrc,
    output wire [1:0] ULASrcA,
    output wire ULASrcB,
    output wire RegWrite,
    output wire [2:0] ImmSrc,
    output wire [3:0] ULAControl,
    output wire halt_ecall,
    output wire halt_ebreak,
    output wire illegal
);

    wire [6:0] op     = instrucao[6:0];
    wire [2:0] funct3 = instrucao[14:12];
    wire [6:0] funct7 = instrucao[31:25];

    wire [1:0] ULAOp;
    wire Branch, Jump, Jalr;
    wire IllegalOp, IllegalAlu;
    reg  BranchTaken;
    reg  IllegalFunct3;

    //Decodificador principal.
    maindec md(
        .op(op),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .MemRead(MemRead),
        .Branch(Branch),
        .ULASrcA(ULASrcA),
        .ULASrcB(ULASrcB),
        .RegWrite(RegWrite),
        .Jump(Jump),
        .Jalr(Jalr),
        .ImmSrc(ImmSrc),
        .ULAOp(ULAOp),
        .IllegalOp(IllegalOp)
    );

    //Decodificador da ULA.
    uladec ad(
        .ULAOp(ULAOp),
        .funct3(funct3),
        .funct7(funct7),
        .opb5(op[5]),
        .ULAControl(ULAControl),
        .IllegalAlu(IllegalAlu)
    );

    //Seleção da condição de desvio condicional (6 branches RV32I).
    always @(*) begin
        case (funct3)
            3'b000:  BranchTaken = Zero;          //BEQ
            3'b001:  BranchTaken = ~Zero;         //BNE
            3'b100:  BranchTaken = LessSigned;    //BLT
            3'b101:  BranchTaken = ~LessSigned;   //BGE
            3'b110:  BranchTaken = LessUnsigned;  //BLTU
            3'b111:  BranchTaken = ~LessUnsigned; //BGEU
            default: BranchTaken = 1'b0;
        endcase
    end

    //Validação de funct3/campos para opcodes fora da ULA.
    always @(*) begin
        IllegalFunct3 = 1'b0;
        case (op)
            7'b0000011: IllegalFunct3 = (funct3 == 3'b011 || funct3 == 3'b110 || funct3 == 3'b111); //LOAD
            7'b0100011: IllegalFunct3 = (funct3 != 3'b000 && funct3 != 3'b001 && funct3 != 3'b010); //STORE
            7'b1100011: IllegalFunct3 = (funct3 == 3'b010 || funct3 == 3'b011);                     //BRANCH
            7'b1100111: IllegalFunct3 = (funct3 != 3'b000);                                         //JALR
            7'b0001111: IllegalFunct3 = (funct3 != 3'b000);                                         //FENCE
            7'b1110011: IllegalFunct3 = (instrucao != 32'h00000073 && instrucao != 32'h00100073);   //SYSTEM
            default:    IllegalFunct3 = 1'b0;
        endcase
    end

    assign halt_ecall  = (instrucao == 32'h00000073);
    assign halt_ebreak = (instrucao == 32'h00100073);
    assign illegal     = IllegalOp | IllegalAlu | IllegalFunct3;

    //Controle do próximo PC: 00 = PC+4, 01 = PC+imm (Branch/JAL), 10 = (rs1+imm)&~1 (JALR).
    assign PCSrc = Jalr ? 2'b10 : (((Branch & BranchTaken) | Jump) ? 2'b01 : 2'b00);

endmodule
