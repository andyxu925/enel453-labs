module tb_setpoint_mux;

    import disk_pkg::*;

    logic clk   = '0;
    logic reset = '0;

    logic signed [POSITION_WIDTH-1:0] s1 = '0;
    logic signed [POSITION_WIDTH-1:0] s2 = '0;
    logic sel = '0;
    logic signed [POSITION_WIDTH-1:0] sp_out;

    logic signed [POSITION_WIDTH-1:0] expected_sp_out = '0;
    int errors = '0;

    setpoint_mux DUT (
        .clk     (clk),
        .reset   (reset),
        .s1      (s1),
        .s2      (s2),
        .sel     (sel),
        .sp_out  (sp_out)
    );

    always #5 clk = ~clk;

    initial begin
        // Check initial reset
        reset = 1'b1;
        s1 = 16'sd512;
        s2 = -16'sd512;
        sel = 1'b0;
        repeat (2) @(posedge clk); #1;
        expected_sp_out = '0;
        if (sp_out !== expected_sp_out) begin
            errors++;
            if (errors <= 10)
                $display("FAIL initial reset: sp_out = %0d, expected %0d", sp_out, expected_sp_out);
        end

        // Check sel = 0 selects s1
        reset = 1'b0;
        s1 = 16'sd1024;
        s2 = -16'sd256;
        sel = 1'b0;
        @(posedge clk); #1;
        expected_sp_out = 16'sd1024;
        if (sp_out !== expected_sp_out) begin
            errors++;
            if (errors <= 10)
                $display("FAIL sel=0: sp_out = %0d, expected %0d", sp_out, expected_sp_out);
        end

        // Check sel = 1 selects s2 (negative)
        sel = 1'b1;
        @(posedge clk); #1;
        expected_sp_out = -16'sd256;
        if (sp_out !== expected_sp_out) begin
            errors++;
            if (errors <= 10)
                $display("FAIL sel=1: sp_out = %0d, expected %0d", sp_out, expected_sp_out);
        end

        // Check changing unselected s1 does not affect sp_out when sel = 1
        s1 = 16'sd2048;
        s2 = 16'sd768;
        sel = 1'b1;
        @(posedge clk); #1;
        expected_sp_out = 16'sd768;
        if (sp_out !== expected_sp_out) begin
            errors++;
            if (errors <= 10)
                $display("FAIL sel=1 update: sp_out = %0d, expected %0d", sp_out, expected_sp_out);
        end

        // Check signed min/max boundaries
        s1 = -16'sd32768;
        s2 = 16'sd32767;
        sel = 1'b0;
        @(posedge clk); #1;
        expected_sp_out = -16'sd32768;
        if (sp_out !== expected_sp_out) begin
            errors++;
            if (errors <= 10)
                $display("FAIL min signed: sp_out = %0d, expected %0d", sp_out, expected_sp_out);
        end

        sel = 1'b1;
        @(posedge clk); #1;
        expected_sp_out = 16'sd32767;
        if (sp_out !== expected_sp_out) begin
            errors++;
            if (errors <= 10)
                $display("FAIL max signed: sp_out = %0d, expected %0d", sp_out, expected_sp_out);
        end

        // Check synchronous reset overrides active inputs
        reset = 1'b1;
        sel = 1'b1;
        s1 = 16'sd4096;
        s2 = 16'sd4096;
        @(posedge clk); #1;
        expected_sp_out = '0;
        if (sp_out !== expected_sp_out) begin
            errors++;
            if (errors <= 10)
                $display("FAIL sync reset: sp_out = %0d, expected %0d", sp_out, expected_sp_out);
        end

        // Check recovery after reset
        reset = 1'b0;
        sel = 1'b0;
        s1 = 16'sd512;
        @(posedge clk); #1;
        expected_sp_out = 16'sd512;
        if (sp_out !== expected_sp_out) begin
            errors++;
            if (errors <= 10)
                $display("FAIL post-reset: sp_out = %0d, expected %0d", sp_out, expected_sp_out);
        end

        if (errors == 0) $display("PASS tb_setpoint_mux");
        else             $display("FAIL tb_setpoint_mux: %0d errors", errors);
        $finish;
    end

endmodule
