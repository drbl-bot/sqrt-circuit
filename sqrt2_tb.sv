`include "sqrt2.sv"

// put your code here
module sqrt2_tb;
    wire CLK;
    wire [15:0] IO_DATA;
    wire IS_NAN;
    wire IS_PINF;
    wire IS_NINF;
    wire RESULT;
    wire ENABLE;


    sqrt2 sqrt_var (
        .IO_DATA(IO_DATA),
        .IS_NAN(IS_NAN),
        .IS_PINF(IS_PINF),
        .IS_NINF(IS_NINF),
        .RESULT(RESULT),
        .CLK(CLK),
        .ENABLE(ENABLE)
    );


    reg clk_;
    initial clk_ = 0;
    always #1 clk_ = ~clk_;

    reg enable_ = 1;

    reg[15:0] data_;

    assign CLK = clk_;
    assign ENABLE = enable_;
    assign IO_DATA = data_;


    integer file;
    initial begin
        file = $fopen("sqrt2_log.csv", "w");

		$fstrobe(file, "TEST_0 (zero)");
        #0 
        enable_ = 0;
        enable_ = 1;
        data_ = 16'h0000;

        #1
        data_ = 16'hzzzz;

        #23

        $fstrobe(file, "\nTEST_1 (negative)");
        #0 
        enable_ = 0;
        enable_ = 1;
        data_ = 16'hbbec;

        #2
        data_ = 16'hzzzz;

        #22

        $fstrobe(file, "\nTEST_2 (negnan)");
        #0 
        enable_ = 0;
        enable_ = 1;
        data_ = 16'hfdec;

        #2
        data_ = 16'hzzzz;

        #22

        $fstrobe(file, "\nTEST_3 (nan)");
        #0 
        enable_ = 0;
        enable_ = 1;
        data_ = 16'h7c04;

        #2
        data_ = 16'hzzzz;

        #22

        $fstrobe(file, "\nTEST_4 (neginf)");
        #0 
        enable_ = 0;
        enable_ = 1;
        data_ = 16'hfc00;

        #2
        data_ = 16'hzzzz;

        #22

        $fstrobe(file, "\nTEST_5 (posinf)");
        #0 
        enable_ = 0;
        enable_ = 1;
        data_ = 16'h7c00;

        #2
        data_ = 16'hzzzz;

        #22

        $fstrobe(file, "\nTEST_6 (denorm 1)");
        #0 
        enable_ = 0;
        enable_ = 1;
        data_ = 16'h01a0;

        #2
        data_ = 16'hzzzz;

        #22

        $fstrobe(file, "\nTEST_7 (denorm 1)");
        #0 
        enable_ = 0;
        enable_ = 1;
        data_ = 16'h00a0;

        #2
        data_ = 16'hzzzz;

        #22

        $fstrobe(file, "\nTEST_8 (norm 1)");
        #0 
        enable_ = 0;
        enable_ = 1;
        data_ = 16'h5230;

        #2
        data_ = 16'hzzzz;

        #22

        $fstrobe(file, "\nTEST_9 (norm 1)");
        #0 
        enable_ = 0;
        enable_ = 1;
        data_ = 16'h74b7;

        #2
        data_ = 16'hzzzz;

        #22

	$finish;
    end

	always @(posedge CLK) begin
            $fstrobe(file, 
				"TIME: %4t | CLK: %0d | IS_NAN: %0d | IS_PINF: %0d | IS_NINF: %0d | RESULT: %0d | IO_DATA: 0x%04h",
				 $time ,CLK, IS_NAN, IS_PINF, IS_NINF, RESULT, IO_DATA
			);
	end

endmodule
