`timescale 1ns / 1ps
//==============================================================================
// Module: setpoint_mux
//
// Purpose
//   Registered 2-to-1 mux that picks between two signed position setpoints
//   (s1 or s2) on the clock edge based on sel. Clears sp_out to 0 on sync
//   reset.
//
// Constants (from disk_pkg)
//   POSITION_WIDTH : width of setpoints, signed 16 bits
//
// Inputs
//   clk    : 100 MHz system clock
//   reset  : sync active-high reset; sets sp_out to 0
//   s1     : setpoint input selected when sel is 0
//   s2     : setpoint input selected when sel is 1
//   sel    : select line (0 -> s1, 1 -> s2)
//
// Outputs
//   sp_out : selected setpoint in encoder counts (signed 16-bit)
//==============================================================================

module setpoint_mux
    import disk_pkg::*;
(
    input  logic                             clk,
    input  logic                             reset,
    input  logic signed [POSITION_WIDTH-1:0] s1,
    input  logic signed [POSITION_WIDTH-1:0] s2,
    input  logic                             sel,
    output logic signed [POSITION_WIDTH-1:0] sp_out
);

    always_ff @(posedge clk) begin
        if (reset) begin
            sp_out <= '0;
        end
        else begin
            case (sel)
                1'b0:    sp_out <= s1;
                1'b1:    sp_out <= s2;
                default: sp_out <= '0;
            endcase
        end
    end

endmodule
