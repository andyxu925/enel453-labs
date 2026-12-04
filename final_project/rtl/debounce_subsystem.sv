module debounce_subsystem
    import disk_pkg::*;
#(
    parameter int CLK_FREQ    = CLK_FREQ_HZ,
    parameter int DEBOUNCE_MS = DEBOUNCE_TIME_MS
) (
    input  logic clk,
    input  logic reset,
    input  logic step_up_button,
    output logic step_up,
    input  logic step_down_button,
    output logic step_down,
    input  logic sequence_button, // ADDED for final project, E2
    output logic seq_sync         // ADDED for final project, E2
);

    // Step-up button (btnR).
    debounce #(
        .CLK_FREQ(CLK_FREQ),          // system clock frequency, Hz
        .STABLE_TIME_MS(DEBOUNCE_MS)  // button must be steady this long
    ) STEP_UP_DEBOUNCE (
        .clk(clk),                    // system clock
        .reset(reset),                // synchronous reset
        .button(step_up_button),      // raw btnR
        .result(step_up)              // debounced: 1 while held
    );

    // Step-down button (btnL).
    debounce #(
        .CLK_FREQ(CLK_FREQ),          // system clock frequency, Hz
        .STABLE_TIME_MS(DEBOUNCE_MS)  // button must be steady this long
    ) STEP_DOWN_DEBOUNCE (
        .clk(clk),                    // system clock
        .reset(reset),                // synchronous reset
        .button(step_down_button),    // raw btnL
        .result(step_down)            // debounced: 1 while held
    );

    // ADDED for final project, E2
    // Setpoint sequence button (btnU).
    debounce #(
        .CLK_FREQ(CLK_FREQ),          // system clock frequency, Hz
        .STABLE_TIME_MS(DEBOUNCE_MS)  // button must be steady this long
    ) SEQ_DEBOUNCE (
        .clk(clk),                    // system clock
        .reset(reset),                // synchronous reset
        .button(sequence_button),     // raw btnU
        .result(seq_sync)             // debounced: 1 while held
    );

endmodule
