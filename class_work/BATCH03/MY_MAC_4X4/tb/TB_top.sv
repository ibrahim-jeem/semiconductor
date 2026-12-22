module TB_test;   
    
    timeunit 1ns;
    timeprecision 1ps;

    //////////////////////////////////////////
    // TESTBENCH SIGNALS
    //////////////////////////////////////////

    logic SYS_CLOCK = 0;
    logic SRST = 0;
    logic [3:0] Ain = 0, Bin = 0;
    logic [11:0] Y;

    // Reference model
    logic [3:0] A_ref, B_ref;
    logic [11:0] Y_expected;

    int error  = 0;
    int checks = 0;
    int EdgeNo = 0;

    // Timing parameters
    time CLK_PERIOD  = 10ns;
    time SRST_offset = 2ns;
    time SRST_width  = 5ns;

    localparam int N_VECTORS = 25;
    localparam int N_CHECKS  = N_VECTORS + 2;

    event reset_done;
    bit reset_completed = 0;

    //////////////////////////////////////////
    // DUT INSTANTIATION
    //////////////////////////////////////////

    MAC_4BIT DUT (
        .SYS_CLOCK(SYS_CLOCK),
        .SRST(SRST),
        .Ain(Ain),
        .Bin(Bin),
        .Y(Y)
    );

    //////////////////////////////////////////
    // CLOCK GENERATOR
    //////////////////////////////////////////

    initial begin
        SYS_CLOCK = 0;

        forever #(CLK_PERIOD/2)
            SYS_CLOCK = ~SYS_CLOCK;
    end

    //////////////////////////////////////////
    // RESET GENERATOR
    //////////////////////////////////////////

    initial begin
        SRST = 0;

        #SRST_offset;
        SRST = 1;

        #SRST_width;
        SRST = 0;

        reset_completed = 1;
        -> reset_done;

        $display("RESET: Completed at %0t", $time);
    end

    //////////////////////////////////////////
    // CLOCKING BLOCKS
    //////////////////////////////////////////

    // Generator: drive inputs at negative edge
    clocking cb_gen @(negedge SYS_CLOCK);
        default output #0;
        output Ain, Bin;
    endclocking

    // Monitor: sample inputs before rising edge
    // and output after NBA updates
    clocking cb_mon @(posedge SYS_CLOCK);
        input #1step Ain, Bin;
        input #0 Y;
    endclocking

    //////////////////////////////////////////
    // GENERATOR TASK
    //////////////////////////////////////////

    task automatic gen_data(
        input int unsigned A_low, A_high,
        input int unsigned B_low, B_high
    );

        logic [3:0] randA, randB;

        randA = $urandom_range(A_high, A_low);
        randB = $urandom_range(B_high, B_low);

        @(cb_gen);

        cb_gen.Ain <= randA;
        cb_gen.Bin <= randB;

        $display(
            "%0t GENERATOR: Ain=%0d Bin=%0d",
            $time, randA, randB
        );

    endtask : gen_data

    //////////////////////////////////////////
    // MONITOR TASK
    //////////////////////////////////////////

    task automatic monitor();

        repeat (N_CHECKS) begin

            @(cb_mon);
            EdgeNo++;

            $display(
                "MONITOR: Edge=%0d Time=%0t Ain=%0d Bin=%0d Y=%0d",
                EdgeNo,
                $time,
                cb_mon.Ain,
                cb_mon.Bin,
                cb_mon.Y
            );

        end

    endtask : monitor

    //////////////////////////////////////////
    // CHECKER TASK
    //////////////////////////////////////////

    task automatic check();

        // Reference state following reset
        A_ref = 0;
        B_ref = 0;
        Y_expected = 12'd0;

        repeat (N_CHECKS) begin

            @(cb_mon);

            // Independent reference accumulator
            Y_expected = Y_expected + A_ref * B_ref;

            checks++;

            // Immediate assertion
            assert (cb_mon.Y === Y_expected)
            else begin
                error++;

                $error(
                    "CHECKER FAIL: Time=%0t Expected=%0d Actual=%0d",
                    $time, Y_expected, cb_mon.Y
                );
            end

            // Model registered operands
            A_ref = cb_mon.Ain;
            B_ref = cb_mon.Bin;

        end

    endtask : check

    //////////////////////////////////////////
    // CONCURRENT ASSERTION PROPERTIES
    // COMMENTED OUT: ACTIVE-HDL LICENSE
    //////////////////////////////////////////

    /*
    // Property 1: Synchronous reset

    property p_reset;
        @(posedge SYS_CLOCK)
        SRST |=> (Y == 12'd0);
    endproperty

    a_reset: assert property (p_reset)
    else begin
        error++;
        $error("ASSERTION FAILED: Synchronous reset");
    end


    // Property 2: MAC accumulation

    property p_mac;
        @(posedge SYS_CLOCK)
        (reset_completed && !SRST)
        |=> (Y == ($past(Y) +
                   $past(DUT.A) * $past(DUT.B)));
    endproperty

    a_mac: assert property (p_mac)
    else begin
        error++;
        $error("ASSERTION FAILED: MAC accumulation");
    end
    */

    //////////////////////////////////////////
    // MAIN TESTBENCH
    //////////////////////////////////////////

    initial begin

        $timeformat(-9, 0, " ns", 4);

        $display("MAIN: Started at %0t", $time);

        // Wait for reset completion event
        @reset_done;

        $display("MAIN: Reset completed at %0t", $time);

        fork

            //////////////////////////////////
            // GENERATOR
            //////////////////////////////////

            begin

                $display("GENERATOR: Started at %0t", $time);

                repeat (N_VECTORS)
                    gen_data(1, 15, 1, 15);

                // Drive zeros after final vector
                @(cb_gen);
                cb_gen.Ain <= 0;
                cb_gen.Bin <= 0;

                $display("GENERATOR: Finished at %0t", $time);

            end

            //////////////////////////////////
            // MONITOR
            //////////////////////////////////

            begin

                $display("MONITOR: Started at %0t", $time);

                monitor();

                $display("MONITOR: Finished at %0t", $time);

            end

            //////////////////////////////////
            // CHECKER
            //////////////////////////////////

            begin

                $display("CHECKER: Started at %0t", $time);

                check();

                $display("CHECKER: Finished at %0t", $time);

            end

        join

        //////////////////////////////////////
        // FINAL REPORT
        //////////////////////////////////////

        $display("\n--------------------------------");
        $display("ALL TASKS COMPLETED at %0t", $time);
        $display("Total checks = %0d", checks);
        $display("Total errors = %0d", error);

        if (error == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $display("--------------------------------\n");

        $finish;

    end

    //////////////////////////////////////////
    // SIMULATION TIMEOUT
    //////////////////////////////////////////

    initial begin
        #1000ns;
        $fatal(1, "TIMEOUT: Simulation did not complete");
    end

endmodule
