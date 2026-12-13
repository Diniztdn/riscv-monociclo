`timescale 1ns/1ps
module maindec(
    input wire [6:0] op,

    output wire [1:0] ResultSrc,
    output wire MemWrite,
    output wire MemRead,
    output wire Branch,
    output wire [1:0] ULASrcA,
    output wire ULASrcB,
    output wire RegWrite,
    output wire Jump,
    output wire Jalr,
    output wire [2:0] ImmSrc,
    output wire [1:0] ULAOp,
    output wire IllegalOp
);

    reg [16:0] controles;

    assign {
        RegWrite,
        ImmSrc,
        ULASrcA,
        ULASrcB,
        MemWrite,
        MemRead,
        ResultSrc,
        Branch,
        ULAOp,
        Jump,
        Jalr,
        IllegalOp
    } = controles;

    always @(*) begin
        case (op)
            //LOAD (lb, lh, lw, lbu, lhu).
            7'b0000011:
                controles = {1'b1, 3'b000, 2'b00, 1'b1, 1'b0, 1'b1, 2'b01, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0};

            //STORE (sb, sh, sw).
            7'b0100011:
                controles = {1'b0, 3'b001, 2'b00, 1'b1, 1'b1, 1'b0, 2'b00, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0};

            //Tipo R.
            7'b0110011:
                controles = {1'b1, 3'b000, 2'b00, 1'b0, 1'b0, 1'b0, 2'b00, 1'b0, 2'b10, 1'b0, 1'b0, 1'b0};

            //Branches (beq, bne, blt, bge, bltu, bgeu).
            7'b1100011:
                controles = {1'b0, 3'b010, 2'b00, 1'b0, 1'b0, 1'b0, 2'b00, 1'b1, 2'b01, 1'b0, 1'b0, 1'b0};

            //Tipo I ALU.
            7'b0010011:
                controles = {1'b1, 3'b000, 2'b00, 1'b1, 1'b0, 1'b0, 2'b00, 1'b0, 2'b10, 1'b0, 1'b0, 1'b0};

            //JAL.
            7'b1101111:
                controles = {1'b1, 3'b011, 2'b00, 1'b0, 1'b0, 1'b0, 2'b10, 1'b0, 2'b00, 1'b1, 1'b0, 1'b0};

            //JALR.
            7'b1100111:
                controles = {1'b1, 3'b000, 2'b00, 1'b1, 1'b0, 1'b0, 2'b10, 1'b0, 2'b00, 1'b0, 1'b1, 1'b0};

            //LUI (0 + imm_u).
            7'b0110111:
                controles = {1'b1, 3'b100, 2'b10, 1'b1, 1'b0, 1'b0, 2'b00, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0};

            //AUIPC (PC + imm_u).
            7'b0010111:
                controles = {1'b1, 3'b100, 2'b01, 1'b1, 1'b0, 1'b0, 2'b00, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0};

            //FENCE (NOP).
            7'b0001111:
                controles = {1'b0, 3'b000, 2'b00, 1'b0, 1'b0, 1'b0, 2'b00, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0};

            //SYSTEM (ECALL, EBREAK).
            7'b1110011:
                controles = {1'b0, 3'b000, 2'b00, 1'b0, 1'b0, 1'b0, 2'b00, 1'b0, 2'b00, 1'b0, 1'b0, 1'b0};

            //Opcode desconhecido.
            default:
                controles = 17'b0_000_00_0_0_0_00_0_00_0_0_1;
        endcase
    end

endmodule
