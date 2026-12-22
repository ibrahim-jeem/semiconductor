//Subtraction Module
//Performs  4-bit substractions

`timescale 1ns/1ps
module sub (
        input logic [3:0] A, B,
        output logic [3:0] Y);

    always_comb begin
        if (A < B) begin
            Y = 4'd15;
        end
        else begin
            Y = A - B;
        end
    end

endmodule
