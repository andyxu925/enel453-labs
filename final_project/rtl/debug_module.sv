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
    output logic        [POSITION_WIDTH-1:0]         mag_out,
    output logic                                     sign_out,
    output logic        [3:0]                        digit_blank
);

    localparam int REV_BITS  = $clog2(COUNTS_PER_REV);

    logic signed [31:0] sp_abs,  sp_deg,  sp_int,  sp_reg;
    logic signed [31:0] e_abs,   e_deg,   e_int,   e_reg;
    logic signed [31:0] cmd_abs, cmd_per, cmd_int, cmd_reg;
    logic signed [31:0] value;

    always_comb begin
        sp_abs = (setpoint < 0) ? -setpoint : setpoint;
        sp_deg = (sp_abs * DEGREES_PER_REV + (32'd1 << (REV_BITS-1))) >> REV_BITS;
        if (sp_deg > 32'd999) begin
            sp_deg = 32'd999;
        end
        sp_int = (setpoint < 0) ? -sp_deg : sp_deg;

        e_abs = (error < 0) ? -error : error;
        e_deg = (e_abs * DEGREES_PER_REV + (32'd1 << (REV_BITS-1))) >> REV_BITS;
        if (e_deg > 32'd999) begin
            e_deg = 32'd999;
        end
        e_int = (error < 0) ? -e_deg : e_deg;

        cmd_abs = (command < 0) ? -command : command;
        cmd_per = (cmd_abs * 32'sd3213 + 32'sd4096) >>> 4'd13;
        cmd_int = (command < 0) ? -cmd_per : cmd_per;
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            sp_reg  <= '0;
            e_reg   <= '0;
            cmd_reg <= '0;
        end else begin
            sp_reg  <= sp_int;
            e_reg   <= e_int;
            cmd_reg <= cmd_int;
        end
    end

    always_comb begin
        case (debug_switch)
            2'b00:   value = $signed({1'b0, display_data});
            2'b01:   value = sp_reg;
            2'b10:   value = e_reg;
            2'b11:   value = cmd_reg;
            default: value = '0;
        endcase
    end

    always_comb begin
        if (debug_switch != 2'b00 && value < 0) begin
            mag_out  = POSITION_WIDTH'(-value);
            sign_out = 1'b1;
        end
        else begin
            mag_out  = POSITION_WIDTH'(value);
            sign_out = 1'b0;
        end
    end

    always_comb begin
        if (debug_switch == 2'b00) begin
            if (display_switch == 1'b0) begin
                digit_blank = 4'b1000;
            end else begin
                digit_blank = 4'b0000;
            end
        end else begin
            if (sign_out == 1'b0) begin
                digit_blank = 4'b1000;
            end else begin
                digit_blank = 4'b0000;
            end
        end
    end

endmodule
