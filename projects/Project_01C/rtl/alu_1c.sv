`timescale 1ns/1ps

// Project 1C: 4-bit, 16-operation registered ALU
// Interface follows ProjectNo1_Batch3_V1_Sent.pdf.
module alu_1c (
    input  logic       SYS_CLOCK,
    input  logic       SRST,
    input  logic [3:0] Ain,
    input  logic [3:0] Bin,
    input  logic [3:0] CONTin,
    output logic [3:0] Y
);

    // Input pipeline registers
    logic [3:0] A;
    logic [3:0] B;
    logic [3:0] ALU_CONT;

    // Combinational ALU result and required status signals
    logic [3:0] ALU_OUT;
    logic Zero, Pos, Neg, GT, LT, EQ, GTS, LTS;

    // Stage 1: capture the three input buses.
    // Inputs are intentionally not reset; the assignment specifies SRST
    // for the Y register.
    always_ff @(posedge SYS_CLOCK) begin
        A        <= Ain;
        B        <= Bin;
        ALU_CONT <= CONTin;
    end

    // Combinational 16-operation ALU. Results are 4-bit values, so
    // arithmetic naturally wraps modulo 16.
    always_comb begin
        ALU_OUT = 4'b0000;
        case (ALU_CONT)
            4'b0000: ALU_OUT = A + B;                         // ADD
            4'b0001: ALU_OUT = A - B;                         // SUB
            4'b0010: ALU_OUT = A + 4'b0001;                   // INC A
            4'b0011: ALU_OUT = A - 4'b0001;                   // DEC A
            4'b0100: ALU_OUT = A << 1;                        // logical shift left
            4'b0101: ALU_OUT = A >> 1;                        // logical shift right
            4'b0110: ALU_OUT = {B[2:0], B[3]};                // rotate B left
            4'b0111: ALU_OUT = {B[0], B[3:1]};                // rotate B right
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

    // Status generation is separate from the ALU operation block.
    // Pos/Neg interpret the 4-bit ALU result as signed two's complement.
    // LTS is implemented as signed less-than, consistent with its name
    // and the paired signed comparison GTS in the assignment.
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

    // Stage 2: register the ALU result. SRST is synchronous and active high.
    always_ff @(posedge SYS_CLOCK) begin
        if (SRST)
            Y <= 4'b0000;
        else
            Y <= ALU_OUT;
    end

endmodule
