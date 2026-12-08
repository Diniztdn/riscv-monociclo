module extend(
    // Os bits do opcode não são necessários.
    input wire [31:7] instr,
    input wire [2:0] immsrc,
    output reg [31:0] immext
);

    always @(*) begin
        case (immsrc)

            //Tipo I.
            3'b000:
                immext = {{20{instr[31]}}, instr[31:20]};

            //Tipo S (Stores).
            3'b001:
                immext = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            //Tipo B (Branches): o bit menos significativo do imediato é sempre 0.
            3'b010:
                immext = {{20{instr[31]}}, instr[7],
                          instr[30:25], instr[11:8], 1'b0};

            //Tipo J (JAL): os campos do imediato J são reorganizados antes da concatenação.
            3'b011:
                immext = {{12{instr[31]}}, instr[19:12],
                          instr[20], instr[30:21], 1'b0};

            //Tipo U (LUI, AUIPC): 20 bits superiores deslocados de 12.
            3'b100:
                immext = {instr[31:12], 12'b0};

            default:
                immext = 32'b0;

        endcase
    end

endmodule
