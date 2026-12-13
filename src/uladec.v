`timescale 1ns/1ps
module uladec(
    input wire [1:0] ULAOp,
    input wire [2:0] funct3,
    input wire [6:0] funct7,
    input wire opb5,
    output reg [3:0] ULAControl,
    output reg IllegalAlu
);

    always @(*) begin
        IllegalAlu = 1'b0;
        ULAControl = 4'd0;

        case (ULAOp)
            //LW/SW/JALR/LUI/AUIPC: soma.
            2'b00:
                ULAControl = 4'd0;

            //Branches: subtração (tb/controller usa Zero, LessSigned, LessUnsigned).
            2'b01:
                ULAControl = 4'd1;

            //Operações tipo R (opb5=1) e tipo I (opb5=0).
            2'b10: begin
                case (funct3)
                    3'b000: begin
                        if (opb5) begin
                            if (funct7 == 7'b0100000)      ULAControl = 4'd1; //SUB
                            else if (funct7 == 7'b0000000) ULAControl = 4'd0; //ADD
                            else IllegalAlu = 1'b1;
                        end else begin
                            ULAControl = 4'd0; //ADDI
                        end
                    end
                    3'b001: begin
                        if (funct7 == 7'b0000000) ULAControl = 4'd5; //SLL / SLLI
                        else IllegalAlu = 1'b1;
                    end
                    3'b010: begin
                        if (!opb5 || funct7 == 7'b0000000) ULAControl = 4'd8; //SLT / SLTI
                        else IllegalAlu = 1'b1;
                    end
                    3'b011: begin
                        if (!opb5 || funct7 == 7'b0000000) ULAControl = 4'd9; //SLTU / SLTIU
                        else IllegalAlu = 1'b1;
                    end
                    3'b100: begin
                        if (!opb5 || funct7 == 7'b0000000) ULAControl = 4'd4; //XOR / XORI
                        else IllegalAlu = 1'b1;
                    end
                    3'b101: begin
                        if (funct7 == 7'b0000000)      ULAControl = 4'd6; //SRL / SRLI
                        else if (funct7 == 7'b0100000) ULAControl = 4'd7; //SRA / SRAI
                        else IllegalAlu = 1'b1;
                    end
                    3'b110: begin
                        if (!opb5 || funct7 == 7'b0000000) ULAControl = 4'd3; //OR / ORI
                        else IllegalAlu = 1'b1;
                    end
                    3'b111: begin
                        if (!opb5 || funct7 == 7'b0000000) ULAControl = 4'd2; //AND / ANDI
                        else IllegalAlu = 1'b1;
                    end
                endcase
            end

            default:
                ULAControl = 4'd0;
        endcase
    end

endmodule
