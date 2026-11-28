module controller(
    input wire [6:0] op,
    input wire [2:0] funct3,
    input wire funct7b5,
    input wire Zero,

    output wire [1:0] ResultSrc,
    output wire MemWrite,
    output wire PCSrc,
    output wire ULASrc,
    output wire RegWrite,
    output wire Jump,
    output wire [1:0] ImmSrc,
    output wire [2:0] ULAControl
);

    wire [1:0] ULAOp;
    wire Branch;

    reg BranchTaken;

    //Decodificador principal.
    maindec md(
        .op(op),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .Branch(Branch),
        .ULASrc(ULASrc),
        .RegWrite(RegWrite),
        .Jump(Jump),
        .ImmSrc(ImmSrc),
        .ULAOp(ULAOp)
    );

    //Decodificador da ULA.
    uladec ad(
        .ULAOp(ULAOp),
        .funct3(funct3),
        .funct7b5(funct7b5),
        .opb5(op[5]),
        .ULAControl(ULAControl)
    );

    //Seleção da condição de desvio condicional (BEQ / BNE).
    always @(*) begin
        case (funct3)
            3'b000:  BranchTaken = Zero;   //BEQ.
            3'b001:  BranchTaken = ~Zero;  //BNE.
            default: BranchTaken = 1'b0;   //Outros branches não suportados.
        endcase
    end

    //Controle do desvio.
    assign PCSrc = (Branch & BranchTaken) | Jump;

endmodule
