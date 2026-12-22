`timescale 1ns/1ps

module alu_1c (
    input  logic SYS_CLOCK,
    input  logic SRST,
    input  logic [3:0] Ain, Bin, CONTin,
    output logic [3:0] Y);

    logic [3:0] A;
    logic [3:0] B;
    logic [3:0] ALU_CONT;

    logic [3:0] ALU_OUT;
    logic Zero, Pos, Neg, GT, LT, EQ, GTS, LTS;

    always_ff @(posedge SYS_CLOCK) begin
        A        <= Ain;
        B        <= Bin;
        ALU_CONT <= CONTin;
    end

    always_comb begin
        ALU_OUT = 4'b0000;
        case (ALU_CONT)
            4'b0000: ALU_OUT = A + B;                         // Add
            4'b0001: ALU_OUT = A - B;                         // Sub
            4'b0010: ALU_OUT = A + 4'b0001;                   // Increment A
            4'b0011: ALU_OUT = A - 4'b0001;                   // Decrement A
            4'b0100: ALU_OUT = A << 1;                        // Left shift A
            4'b0101: ALU_OUT = A >> 1;                        // Right shift A
            4'b0110: ALU_OUT = {B[2:0], B[3]};                // Left rotate B
            4'b0111: ALU_OUT = {B[0], B[3:1]};                // Right rotate B
            4'b1000: ALU_OUT = ~A;                            // NOT A
            4'b1001: ALU_OUT = ~B;                            // NOT B
            4'b1010: ALU_OUT = A & B;                         // AND
            4'b1011: ALU_OUT = A | B;                         // OR
            4'b1100: ALU_OUT = ~(A & B);                      // NAND
            4'b1101: ALU_OUT = ~(A | B);                      // NOR
            4'b1110: ALU_OUT = A ^ B;                         // XOR
            4'b1111: ALU_OUT = ~(A ^ B);                      // XNOR
            default: ALU_OUT = 4'b0000;
        endcase
    end

    always_comb begin
        Zero = (ALU_OUT == 4'b0000);
        Pos  = ($signed(ALU_OUT) > 0);
        Neg  = ($signed(ALU_OUT) < 0);
        GT   = (A > B);
        LT   = (A < B);
        EQ   = (A == B);
        GTS  = ($signed(A) > $signed(B));
        LTS  = ($signed(A) < $signed(B));
    end

    always_ff @(posedge SYS_CLOCK) begin
        if (SRST)
            Y <= 4'b0000;
        else
            Y <= ALU_OUT;
    end

endmodule
