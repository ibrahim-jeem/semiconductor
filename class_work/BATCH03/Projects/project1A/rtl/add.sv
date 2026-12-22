// ADD Module
// Performs 4-bit addition.
// output is 4-bit

`timescale 1ns/1ps
module add (
        input  logic [3:0] A, B,
        output logic [3:0] Y);
    logic cout;
    logic [3:0] sum;

    always_comb begin
        {cout, sum} = A + B;

        if (cout == 1'b1) begin
            Y = 4'd15;
        end
        else begin
            Y = sum;
        end
    end

endmodule

