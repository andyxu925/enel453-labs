`timescale 1ns / 1ps
//==============================================================================
// Module: setpoint_sequence
//
// Purpose
//   Cycles the position setpoint through four preset encoder targets (512,
//   1024, 1536, and 2048 counts). Pressing sequence_button starts and stops
//   the sequence (toggling `running`). While it's running, every sequence_tick
//   advances to the next step on the clock edge. With 2048 counts per rev,
//   those four steps are 90, 180, 270, and 360 degrees—and after step 3 (2048)
//   it wraps back around to step 0 (512).
//
// Edge detection & start/stop toggle
//   Because sequence_button is debounced, it stays at 1 for as long as someone
//   holds it down. We only want one toggle per press, not every clock cycle, so
//   we watch for a rising edge (`sequence_button && !sq_previous`):
//
//     clk             __/--\__/--\__/--\__/--\__/--\__/--\__
//     sequence_button ________/-------------------------------
//     sq_previous     ______________/-------------------------
//     sq_pressed      ________/-----\_________________________
//     running         0             | 1                       (flips once)
//
// Constants (from disk_pkg)
//   POSITION_WIDTH : width of setpoint, signed 16 bits
//
// Local parameters
//   sp1..sp4       : preset encoder targets (512, 1024, 1536, 2048)
//
// Inputs
//   clk             : 100 MHz system clock
//   reset           : sync active-high reset; clears `running` and `sp` to 0
//   sequence_button : debounced start/stop button (1 while held)
//   sequence_tick   : step pulse; advances `sp` when `running` is 1
//
// Outputs
//   setpoint        : target disk position in encoder counts (signed 16-bit)
//   running         : 1 while stepping through the sequence, 0 when stopped
//
// Internal signals
//   sq_previous     : `sequence_button` delayed by one clock cycle
//   sq_pressed      : single-cycle pulse on rising edge of `sequence_button`
//   sp              : 2-bit step counter (0..3) picking sp1..sp4
//==============================================================================

module setpoint_sequence
    import disk_pkg::*;
(
    input  logic                             clk,
    input  logic                             reset,
    input  logic                             sequence_button,
    input  logic                             sequence_tick,
    output logic signed [POSITION_WIDTH-1:0] setpoint,
    output logic                             running
);

    localparam int sp1 = 'sd512;
    localparam int sp2 = 'sd1024;
    localparam int sp3 = 'sd1536;
    localparam int sp4 = 'sd2048;

    logic       sq_previous;
    logic       sq_pressed;
    logic [1:0] sp;

    // Remember the button levels from the previous clock cycle. No reset is
    // needed: these registers just follow the buttons, and debounce holds the
    // buttons at 0 during reset anyway.
    always_ff @(posedge clk) begin
        sq_previous <= sequence_button;
    end

    // Rising edge = pressed now, but not pressed one cycle ago.
    assign sq_pressed = sequence_button && !sq_previous;

    always_ff @(posedge clk) begin
        if (reset) begin
            running <= '0;
        end else begin
            if (sq_pressed) begin
                running <= ~running;
            end
        end
    end

    always_ff @(posedge clk) begin
        if (reset || (sq_pressed && !running)) begin
            sp <= '0;
        end else begin
            if (running && sequence_tick) begin
                sp <= sp + 1'b1;
            end else begin
                sp <= sp;
            end
        end
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            setpoint <= '0;
        end else begin
            case (sp)
                2'b00:   setpoint <= sp1;
                2'b01:   setpoint <= sp2;
                2'b10:   setpoint <= sp3;
                2'b11:   setpoint <= sp4;
                default: setpoint <= '0;
            endcase
        end
    end

endmodule
