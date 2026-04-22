`timescale 1ns/1ps

module control_tb;

    // -----------------------------
    // DUT signals
    // -----------------------------
    reg clk;
    reg areset;
    reg bump_left;
    reg bump_right;
    reg ground;
    reg dig;

    wire walk_left;
    wire walk_right;
    wire aaah;
    wire digging;

    // -----------------------------
    // Instantiate DUT
    // -----------------------------
    lemming_fsm dut (
        .clk(clk),
        .areset(areset),
        .bump_left(bump_left),
        .bump_right(bump_right),
        .ground(ground),
        .dig(dig),
        .walk_left(walk_left),
        .walk_right(walk_right),
        .aaah(aaah),
        .digging(digging)
    );

    // -----------------------------
    // Clock generation (10ns)
    // -----------------------------
    always #5 clk = ~clk;

    // -----------------------------
    // Task: apply one stimulus cycle
    // -----------------------------
    task apply_inputs(
        input bl,
        input br,
        input g,
        input d
    );
    begin
        bump_left  = bl;
        bump_right = br;
        ground     = g;
        dig        = d;
        @(posedge clk);
    end
    endtask

    // -----------------------------
    // Initial block
    // -----------------------------
    integer i;
    initial begin
        // Dump waveforms
        $dumpfile("lemming_fsm.vcd");
        $dumpvars(0, control_tb);

        // Init
        clk        = 0;
        bump_left  = 0;
        bump_right = 0;
        ground     = 1;
        dig        = 0;

        // -------------------------
        // Async reset
        // -------------------------
        areset = 1;
        #7;
        areset = 0;

        // -------------------------
        // BASIC WALKING
        // -------------------------
        repeat (5) apply_inputs(0, 0, 1, 0);

        // -------------------------
        // BUMP LEFT → TURN RIGHT
        // -------------------------
        apply_inputs(1, 0, 1, 0);
        repeat (4) apply_inputs(0, 0, 1, 0);

        // -------------------------
        // BUMP RIGHT → TURN LEFT
        // -------------------------
        apply_inputs(0, 1, 1, 0);
        repeat (4) apply_inputs(0, 0, 1, 0);

        // -------------------------
        // DIG LEFT
        // -------------------------
        dig = 1;
        repeat (5) apply_inputs(0, 0, 1, 1);
        dig = 0;

        // -------------------------
        // FALL SHORT (NO SPLAT)
        // -------------------------
        ground = 0;
        repeat (10) apply_inputs(0, 0, 0, 0);
        ground = 1;
        repeat (4) apply_inputs(0, 0, 1, 0);

        // -------------------------
        // FALL LONG → SPLAT
        // -------------------------
        ground = 0;
        repeat (25) apply_inputs(0, 0, 0, 0);
        ground = 1;
        repeat (5) apply_inputs(0, 0, 1, 0);

        // -------------------------
        // RANDOMIZED STRESS TEST
        // (100+ cases)
        // -------------------------
        for (i = 0; i < 100; i = i + 1) begin
            apply_inputs(
                $random % 2,
                $random % 2,
                $random % 2,
                $random % 2
            );
        end

        // -------------------------
        // Finish
        // -------------------------
        #50;
        $finish;
    end

endmodule
