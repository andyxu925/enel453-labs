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
        case (sp)
            2'b00:   setpoint <= sp1;
            2'b01:   setpoint <= sp2;
            2'b10:   setpoint <= sp3;
            2'b11:   setpoint <= sp4;
            default: setpoint <= '0;
        endcase
    end

endmodule
