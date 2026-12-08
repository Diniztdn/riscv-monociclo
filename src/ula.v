//Módulo de adição.
module ula_add(
    input wire [31:0] A,
    input wire [31:0] B,
    output wire [31:0] Result
);

    assign Result = A + B;

endmodule

//Módulo de subtração.
module ula_sub(
    input wire [31:0] A,
    input wire [31:0] B,
    output wire [31:0] Result,
    output wire Overflow
);

    assign Result = A - B;

    assign Overflow =
        (A[31] ^ B[31]) & (Result[31] ^ A[31]);

endmodule

//Módulo And.
module ula_and(
    input wire [31:0] A,
    input wire [31:0] B,
    output wire [31:0] Result
);

    assign Result = A & B;

endmodule

//Módulo Or.
module ula_or(
    input wire [31:0] A,
    input wire [31:0] B,
    output wire [31:0] Result
);

    assign Result = A | B;

endmodule

//Módulo Set Less Than (com sinal).
module ula_slt(
    input wire [31:0] SubResult,
    input wire Overflow,
    output wire [31:0] Result
);

    assign Result = {
        31'b0,
        (SubResult[31] ^ Overflow)
    };

endmodule

//Integração dos módulos e administração dos sinais de entrada e saída.
module ula(
    input wire [31:0] A,
    input wire [31:0] B,
    input wire [3:0] ULAControl,
    output reg [31:0] Result,
    output wire Zero,
    output wire LessSigned,
    output wire LessUnsigned
);

    wire [31:0] AddResult;
    wire [31:0] SubResult;
    wire [31:0] AndResult;
    wire [31:0] OrResult;
    wire [31:0] SLTResult;

    wire Overflow;

    ula_add add_unit(
        .A(A),
        .B(B),
        .Result(AddResult)
    );

    ula_sub sub_unit(
        .A(A),
        .B(B),
        .Result(SubResult),
        .Overflow(Overflow)
    );

    ula_and and_unit(
        .A(A),
        .B(B),
        .Result(AndResult)
    );

    ula_or or_unit(
        .A(A),
        .B(B),
        .Result(OrResult)
    );

    ula_slt slt_unit(
        .SubResult(SubResult),
        .Overflow(Overflow),
        .Result(SLTResult)
    );

    assign LessSigned   = SLTResult[0];
    assign LessUnsigned = (A < B);

    always @(*) begin
        //Analisando a operação selecionada.
        case (ULAControl)
            4'd0: Result = AddResult;
            4'd1: Result = SubResult;
            4'd2: Result = AndResult;
            4'd3: Result = OrResult;
            4'd4: Result = A ^ B;
            4'd5: Result = A << B[4:0];
            4'd6: Result = A >> B[4:0];
            4'd7: Result = $signed(A) >>> B[4:0];
            4'd8: Result = SLTResult;
            4'd9: Result = {31'b0, LessUnsigned};
            default: Result = 32'b0;
        endcase
    end

    assign Zero = (Result == 32'b0);

endmodule
