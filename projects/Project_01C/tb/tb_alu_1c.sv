`timescale 1ns/1ps

module tb_alu_1c;
    logic SYS_CLOCK = 1'b0;
    logic SRST = 1'b0;
    logic [3:0] Ain = 4'b0, Bin = 4'b0, CONTin = 4'b0;
    logic [3:0] Y;
    int unsigned tests = 0;
    int unsigned errors = 0;

    alu_1c DUT (
        .SYS_CLOCK(SYS_CLOCK), .SRST(SRST),
        .Ain(Ain), .Bin(Bin), .CONTin(CONTin), .Y(Y)
    );

    always #5 SYS_CLOCK = ~SYS_CLOCK;

    function automatic logic [3:0] reference_alu(
        input logic [3:0] a, b, op
    );
        case (op)
            4'h0: reference_alu = a + b;
            4'h1: reference_alu = a - b;
            4'h2: reference_alu = a + 4'd1;
            4'h3: reference_alu = a - 4'd1;
            4'h4: reference_alu = a << 1;
            4'h5: reference_alu = a >> 1;
            4'h6: reference_alu = {b[2:0], b[3]};
            4'h7: reference_alu = {b[0], b[3:1]};
            4'h8: reference_alu = ~a;
            4'h9: reference_alu = ~b;
            4'hA: reference_alu = a & b;
            4'hB: reference_alu = a | b;
            4'hC: reference_alu = ~(a & b);
            4'hD: reference_alu = ~(a | b);
            4'hE: reference_alu = a ^ b;
            4'hF: reference_alu = ~(a ^ b);
            default: reference_alu = 4'h0;
        endcase
    endfunction

    task automatic apply_and_check(
        input logic [3:0] a, b, op
    );
        logic [3:0] expected;
        begin
            expected = reference_alu(a, b, op);
            // Drive away from the active clock edge.
            @(negedge SYS_CLOCK);
            Ain = a;
            Bin = b;
            CONTin = op;
            // First edge captures the inputs; allow combinational ALU to settle.
            @(posedge SYS_CLOCK);
            #1;
            // Second edge captures the ALU result into Y.
            @(posedge SYS_CLOCK);
            #1;
            tests++;
            if (Y !== expected) begin
                errors++;
                $error("Mismatch: A=%h B=%h OP=%h expected=%h actual=%h",
                       a, b, op, expected, Y);
            end
        end
    endtask

    initial begin
        // Verify synchronous reset: Y clears on a clock edge, not immediately.
        @(negedge SYS_CLOCK);
        SRST = 1'b1;
        @(posedge SYS_CLOCK);
        #1;
        if (Y !== 4'h0) begin
            errors++;
            $error("Synchronous reset failed: Y=%h", Y);
        end
        @(negedge SYS_CLOCK);
        SRST = 1'b0;

        // Exhaust all 16 x 16 x 16 combinations = 4096 functional vectors.
        for (int op = 0; op < 16; op++) begin
            for (int a = 0; a < 16; a++) begin
                for (int b = 0; b < 16; b++) begin
                    apply_and_check(a[3:0], b[3:0], op[3:0]);
                end
            end
        end

        // Check status flags on registered A/B and combinational ALU_OUT.
        // Select A=8 (-8), B=7 (+7), operation ADD => 4'hF (-1).
        @(negedge SYS_CLOCK);
        Ain = 4'h8; Bin = 4'h7; CONTin = 4'h0;
        @(posedge SYS_CLOCK);
        #1;
        if (DUT.Zero !== 1'b0 || DUT.Pos !== 1'b0 || DUT.Neg !== 1'b1 ||
            DUT.GT !== 1'b1 || DUT.LT !== 1'b0 || DUT.EQ !== 1'b0 ||
            DUT.GTS !== 1'b0 || DUT.LTS !== 1'b1) begin
            errors++;
            $error("Status flag check failed");
        end

        $display("--------------------------------------------------");
        $display("Project 1C verification completed");
        $display("Functional vectors checked: %0d", tests);
        $display("Errors: %0d", errors);
        $display("--------------------------------------------------");
        if (errors == 0) $display("PASS");
        else $fatal(1, "FAIL: %0d errors", errors);
        $finish;
    end
endmodule
