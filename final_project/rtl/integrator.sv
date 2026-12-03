module integrator
    import disk_pkg::*;
#(
    parameter int IN_WIDTH  = 16,
    parameter int KI_WIDTH  = 4,
    parameter int FRAC_BITS = 4,  // was 0
    parameter int OUT_WIDTH = IN_WIDTH + KI_WIDTH + 2,
    parameter int OUT_MAX   =  255,  // (2**(OUT_WIDTH - 1)) - 1,   // +255
    parameter int OUT_MIN   = -255   // -(2**(OUT_WIDTH - 1))       // -255
) (
    input  logic                        clk,
    input  logic                        reset,
    input  logic                        sample_tick,
    input  logic                        anti_windup,
    input  logic signed [IN_WIDTH:0]    error,
    input  logic        [KI_WIDTH-1:0]  ki,
    output logic signed [OUT_WIDTH-1:0] i_action
);

    // error needs one bit more than its inputs; product is error x (kp plus a sign bit).
    localparam int PRODUCT_WIDTH = IN_WIDTH + 1 + 4 + KI_WIDTH + 1;            // 22 for the disk
    // The limits are compared at a width that holds both the product and the limits.
    localparam int CMP_WIDTH = (OUT_WIDTH > PRODUCT_WIDTH) ? OUT_WIDTH : PRODUCT_WIDTH;
    localparam logic signed [CMP_WIDTH-1:0] LIMIT_HIGH = CMP_WIDTH'(OUT_MAX);
    localparam logic signed [CMP_WIDTH-1:0] LIMIT_LOW  = CMP_WIDTH'(OUT_MIN);

    logic signed [PRODUCT_WIDTH-1:0]   product;
    logic signed [PRODUCT_WIDTH-1:0]   scaled;
    logic signed [CMP_WIDTH-1:0]       wide;
    logic signed [IN_WIDTH+4:0]        accum;

    // ki is unsigned. Putting a 0 in front of it ({1'b0, ki}) and marking it
    // $signed makes it a positive signed number, so this is a signed multiply.
    // (If one operand were left unsigned, SystemVerilog would treat the WHOLE
    // multiply as unsigned, and negative errors would come out as huge
    // positive numbers.)
    assign product = accum * $signed({1'b0, ki});

    // Undo the fixed-point scaling of the gain (no change when FRAC_BITS = 0).
    assign scaled = product >>> FRAC_BITS;

    // Sign-extend to the comparison width (scaled is signed, so the cast keeps the sign).
    assign wide = CMP_WIDTH'(scaled);

    always_ff @(posedge clk) begin
        if (reset) begin
            accum <= '0;
        end else if (sample_tick) begin
            if (ki == '0) begin 
                accum <= '0;
            end else if (!(anti_windup && ((wide >= LIMIT_HIGH && error > 0) || (wide <= LIMIT_LOW && error < 0)))) begin
                accum <= accum + error;
            end
        end
    end

    // Limit, and register once per sample. The comparisons are done at full
    // width; only a value already known to be within the limits is cut down
    // to OUT_WIDTH bits.
    always_ff @(posedge clk) begin
        if (reset) begin
            i_action <= '0;
        end else if (sample_tick) begin
            if (wide > LIMIT_HIGH)
                i_action <= OUT_WIDTH'(LIMIT_HIGH);        // limit: OUT_MAX
            else if (wide < LIMIT_LOW)
                i_action <= OUT_WIDTH'(LIMIT_LOW);         // limit: OUT_MIN
            else
                i_action <= OUT_WIDTH'(wide);              // in range: keep the low bits
        end
    end

endmodule
