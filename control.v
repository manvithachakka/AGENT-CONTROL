module lemming_fsm (
    input  wire clk,
    input  wire areset,        // async reset
    input  wire bump_left,
    input  wire bump_right,
    input  wire ground,
    input  wire dig,

    output reg  walk_left,
    output reg  walk_right,
    output reg  aaah,
    output reg  digging
);

    // -----------------------------
    // State encoding (UNCHANGED)
    // -----------------------------
    parameter left  = 3'b000,
              right = 3'b001,
              fallr = 3'b010,
              falll = 3'b011,
              digr  = 3'b100,
              digl  = 3'b101,
              splat = 3'b110;

    reg [2:0] state, nst;

    // -----------------------------
    // Separate fall counters
    // -----------------------------
    reg [5:0] fallcntl;
    reg [5:0] fallcntr;

    // -----------------------------
    // Sequential logic
    // -----------------------------
    always @(posedge clk or posedge areset) begin
        if (areset) begin
            state    <= left;
            fallcntl <= 6'd0;
            fallcntr <= 6'd0;
        end else begin
            state <= nst;

            // Count left fall
            if (state == falll)
                fallcntl <= fallcntl + 6'd1;
            else
                fallcntl <= 6'd0;

            // Count right fall
            if (state == fallr)
                fallcntr <= fallcntr + 6'd1;
            else
                fallcntr <= 6'd0;
        end
    end

    // -----------------------------
    // Next-state logic
    // -----------------------------
    always @(*) begin
        nst = state;

        case (state)

            left: begin
                if (!ground)
                    nst = falll;
                else if (dig)
                    nst = digl;
                else if (bump_left)
                    nst = right;
            end

            right: begin
                if (!ground)
                    nst = fallr;
                else if (dig)
                    nst = digr;
                else if (bump_right)
                    nst = left;
            end

            falll: begin
                if (ground) begin
                    if (fallcntl >= 6'd20)
                        nst = splat;
                    else
                        nst = left;
                end
            end

            fallr: begin
                if (ground) begin
                    if (fallcntr >= 6'd20)
                        nst = splat;
                    else
                        nst = right;
                end
            end

            digl: begin
                if (!ground)
                    nst = falll;
            end

            digr: begin
                if (!ground)
                    nst = fallr;
            end

            splat: begin
                nst = splat;   // terminal state
            end

            default: nst = left;
        endcase
    end

    // -----------------------------
    // Output logic (Moore FSM)
    // -----------------------------
    always @(*) begin
        walk_left  = 1'b0;
        walk_right = 1'b0;
        aaah       = 1'b0;
        digging    = 1'b0;

        case (state)
            left:  walk_left  = 1'b1;
            right: walk_right = 1'b1;
            falll,
            fallr: aaah       = 1'b1;
            digl,
            digr:  digging    = 1'b1;
            default: ; // splat
        endcase
    end

endmodule
