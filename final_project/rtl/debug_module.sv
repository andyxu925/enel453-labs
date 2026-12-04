`timescale 1ns / 1ps
//==============================================================================
// Module: debug_module
//
// Purpose
//   Prepares magnitude, sign, and 4-digit blanking outputs for the debug
//   display based on `debug_switch`. It converts signed `setpoint` and `error`
//   values from encoder counts into degrees (clamped to 999), scales signed
//   `command` magnitude into percentage units, and passes through `display_data`
//   when selected. Pipeline stages register inputs, compute conversions, and
//   latch the selected display outputs.
//
// Constants (from disk_pkg)
//   COUNTS_PER_REV  : encoder counts per full revolution
//   POSITION_WIDTH  : width of position/setpoint signals
//   COMMAND_WIDTH   : width of signed command input
//   DEGREES_PER_REV : degrees per full revolution (e.g., 360)
//
// Local parameters
//   REV_BITS        : bit width needed to represent COUNTS_PER_REV
//
// Inputs
//   clk            : 100 MHz system clock
//   reset          : sync active-high reset; clears outputs (`digit_blank` = 4'b1000)
//   display_switch : selects blanking mode in `debug_switch == 2'b00`
//   display_data   : raw position/display value for `debug_switch == 2'b00`
//   setpoint       : signed target position in encoder counts
//   error          : signed position error in encoder counts
//   command        : signed control command value
//   debug_switch   : selects output source (00: display_data, 01: setpoint deg,
//                    10: error deg, 11: command scaled)
//
// Outputs
//   mag_out        : unsigned magnitude sent to the display
//   sign_out       : sign indicator for the selected signal (1 when negative)
//   digit_blank    : 4-bit display blanking control
//
// Internal signals
//   sp_abs_r, e_abs_r, cmd_abs_r : registered magnitudes of inputs
//   sp_neg_r, e_neg_r, cmd_neg_r : registered negative-sign flags
//   sp_deg, e_deg, cmd_per       : combinational converted degree and command values
//   sp_mag_r, e_mag_r, cmd_mag_r : registered converted magnitudes
//   sp_sign_r, e_sign_r, cmd_sign_r : registered sign bits aligned with converted mags
//==============================================================================

module debug_module
    import disk_pkg::*;
(
    input  logic                                     clk,
    input  logic                                     reset,
    input  logic                                     display_switch,
    input  logic        [$clog2(COUNTS_PER_REV)-1:0] display_data,
    input  logic signed [POSITION_WIDTH-1:0]         setpoint,
    input  logic signed [POSITION_WIDTH:0]           error,
    input  logic signed [COMMAND_WIDTH-1:0]          command,
    input  logic        [1:0]                        debug_switch,
    output logic        [POSITION_WIDTH:0]           mag_out,
    output logic                                     sign_out,
    output logic        [3:0]                        digit_blank
);

    localparam int REV_BITS  = $clog2(COUNTS_PER_REV);

    logic [31:0] sp_abs_r,  e_abs_r,  cmd_abs_r;
    logic        sp_neg_r,  e_neg_r,  cmd_neg_r;
    logic [31:0] sp_deg,    e_deg,    cmd_per;
    logic [31:0] sp_mag_r,  e_mag_r,  cmd_mag_r;
    logic        sp_sign_r, e_sign_r, cmd_sign_r;

    always_ff @(posedge clk) begin
        if (reset) begin
            sp_abs_r  <= '0;
            sp_neg_r  <= '0;
            e_abs_r   <= '0;
            e_neg_r   <= '0;
            cmd_abs_r <= '0;
            cmd_neg_r <= '0;
        end else begin
            sp_abs_r  <= (setpoint < 0) ? -32'(setpoint) : 32'(setpoint);
            sp_neg_r  <= (setpoint < 0);
            e_abs_r   <= (error < 0) ? -32'(error) : 32'(error);
            e_neg_r   <= (error < 0);
            cmd_abs_r <= (command < 0) ? -32'(command) : 32'(command);
            cmd_neg_r <= (command < 0);
        end
    end

    always_comb begin
        sp_deg = (sp_abs_r * DEGREES_PER_REV) >> REV_BITS;
        if (sp_deg > 32'd999) begin
            sp_deg = 32'd999;
        end

        e_deg = (e_abs_r * DEGREES_PER_REV) >> REV_BITS;
        if (e_deg > 32'd999) begin
            e_deg = 32'd999;
        end

        cmd_per = (cmd_abs_r * 32'd3213) >> 4'd13;
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            sp_mag_r   <= '0;
            sp_sign_r  <= '0;
            e_mag_r    <= '0;
            e_sign_r   <= '0;
            cmd_mag_r  <= '0;
            cmd_sign_r <= '0;
        end else begin
            sp_mag_r   <= sp_deg;
            sp_sign_r  <= sp_neg_r;
            e_mag_r    <= e_deg;
            e_sign_r   <= e_neg_r;
            cmd_mag_r  <= cmd_per;
            cmd_sign_r <= cmd_neg_r;
        end
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            mag_out     <= '0;
            sign_out    <= '0;
            digit_blank <= 4'b1000;
        end else begin
            case (debug_switch)
                2'b00: begin
                    mag_out  <= display_data;
                    sign_out <= '0;
                    if (display_switch == 1'b0) begin
                        digit_blank <= 4'b1000;
                    end else begin
                        digit_blank <= 4'b0000;
                    end
                end
                2'b01: begin
                    mag_out  <= sp_mag_r;
                    sign_out <= sp_sign_r;
                    if (sp_sign_r == 1'b0) begin
                        digit_blank <= 4'b1000;
                    end else begin
                        digit_blank <= 4'b0000;
                    end
                end
                2'b10: begin
                    mag_out  <= e_mag_r;
                    sign_out <= e_sign_r;
                    if (e_sign_r == 1'b0) begin
                        digit_blank <= 4'b1000;
                    end else begin
                        digit_blank <= 4'b0000;
                    end
                end
                2'b11: begin
                    mag_out  <= cmd_mag_r;
                    sign_out <= cmd_sign_r;
                    if (cmd_sign_r == 1'b0) begin
                        digit_blank <= 4'b1000;
                    end else begin
                        digit_blank <= 4'b0000;
                    end
                end
                default: begin
                    mag_out     <= '0;
                    sign_out    <= '0;
                    digit_blank <= 4'b1000;
                end
            endcase
        end
    end

endmodule
