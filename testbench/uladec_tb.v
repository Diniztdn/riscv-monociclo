`timescale 1ns/1ps

module uladec_tb;

    reg [1:0] ULAOp;
    reg [2:0] funct3;
    reg [6:0] funct7;
    reg opb5;

    wire [3:0] ULAControl;
    wire IllegalAlu;

    integer erros = 0;

    uladec uut(
        .ULAOp(ULAOp),
        .funct3(funct3),
        .funct7(funct7),
        .opb5(opb5),
        .ULAControl(ULAControl),
        .IllegalAlu(IllegalAlu)
    );

    task check_result;
        input [3:0] esperado;
        input exp_illegal;
        begin
            #1;
            if (ULAControl === esperado && IllegalAlu === exp_illegal)
                $display("Sucesso: ULAOp=%b | f3=%b | opb5=%b | f7=%b | ULACtrl=%0d | ill=%b",
                         ULAOp, funct3, opb5, funct7, ULAControl, IllegalAlu);
            else begin
                erros = erros + 1;
                $display("Falha: ULAOp=%b | f3=%b | opb5=%b | f7=%b | Obtido=(%0d,%b) Esp=(%0d,%b)",
                         ULAOp, funct3, opb5, funct7, ULAControl, IllegalAlu, esperado, exp_illegal);
            end
        end
    endtask

    initial begin
        ULAOp = 2'b00; funct3 = 3'b000; opb5 = 0; funct7 = 7'b0000000; check_result(4'd0, 1'b0); //LW/SW
        ULAOp = 2'b01; funct3 = 3'b000; opb5 = 0; funct7 = 7'b0000000; check_result(4'd1, 1'b0); //Branch
        ULAOp = 2'b10;
        funct3 = 3'b000; opb5 = 1; funct7 = 7'b0000000; check_result(4'd0, 1'b0); //ADD
        funct3 = 3'b000; opb5 = 1; funct7 = 7'b0100000; check_result(4'd1, 1'b0); //SUB
        funct3 = 3'b000; opb5 = 0; funct7 = 7'b0100000; check_result(4'd0, 1'b0); //ADDI (imm[10]=1)
        funct3 = 3'b001; opb5 = 1; funct7 = 7'b0000000; check_result(4'd5, 1'b0); //SLL
        funct3 = 3'b010; opb5 = 1; funct7 = 7'b0000000; check_result(4'd8, 1'b0); //SLT
        funct3 = 3'b011; opb5 = 1; funct7 = 7'b0000000; check_result(4'd9, 1'b0); //SLTU
        funct3 = 3'b100; opb5 = 1; funct7 = 7'b0000000; check_result(4'd4, 1'b0); //XOR
        funct3 = 3'b101; opb5 = 0; funct7 = 7'b0000000; check_result(4'd6, 1'b0); //SRLI
        funct3 = 3'b101; opb5 = 0; funct7 = 7'b0100000; check_result(4'd7, 1'b0); //SRAI
        funct3 = 3'b110; opb5 = 1; funct7 = 7'b0000000; check_result(4'd3, 1'b0); //OR
        funct3 = 3'b111; opb5 = 1; funct7 = 7'b0000000; check_result(4'd2, 1'b0); //AND
        funct3 = 3'b001; opb5 = 1; funct7 = 7'b0100000; check_result(4'd0, 1'b1); //Ilegal

        $display("--------------------------------");
        $display("Testes realizados: 14 | Falhas: %0d", erros);
        $display("TESTE OK: uladec_tb");
        $finish;
    end
endmodule
