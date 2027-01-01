`timescale 1ns/1ps

module traffic_light_tb;

    //Declaring testbench signals
    reg clk;
    reg reset;

    wire a_green, a_yellow, a_red;
    wire b_green, b_yellow, b_red;

    //Connect the traffic light controller
    //CLK_FREQ = 10 for faster simulation

  traffic_light #(10) dut (.clk(clk), .reset(reset),

        .a_green(a_green),
        .a_yellow(a_yellow),
        .a_red(a_red),

        .b_green(b_green),
        .b_yellow(b_yellow),
        .b_red(b_red)
    );

    //Generating clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
	
  	//Display waveform after running
   initial begin
    $dumpfile("traffic_light.vcd");
    $dumpvars(0, traffic_light_tb);
	end
  
    //Display output changes
    initial begin
        $monitor("Time=%0t | A: %b%b%b | B: %b%b%b",
                 $time,
                 a_red, a_yellow, a_green,
                 b_red, b_yellow, b_green);
    end

    // Check that both roads are never Green together
    always @(posedge clk) begin
        #1;
        if (a_green && b_green) begin
            $display("ERROR: Both roads are Green!");
            $finish;
        end
    end

        task automatic check_lights(
    input [5:0] expected,
    input integer state_num,
    input integer cycle_num
);
    reg [5:0] actual;
    begin
        actual = {a_red, a_yellow, a_green,
                  b_red, b_yellow, b_green};

        if (actual !== expected) begin
            $display("FAIL: S%0d, cycle %0d: got %b, expected %b",
                     state_num, cycle_num, actual, expected);
            $fatal(1);
        end
    end
endtask

task automatic check_phase(
    input [5:0] expected,
    input integer cycles,
    input integer state_num
);
    integer i;
    begin
        // Check the outputs once during every clock cycle of this state.
        for (i = 1; i <= cycles; i = i + 1) begin
            @(negedge clk);
            #1;
            check_lights(expected, state_num, i);
        end

        // The next rising edge should move the FSM to the next state.
        @(posedge clk);
        #1;

        $display("PASS: S%0d outputs stayed correct for %0d cycles",
                 state_num, cycles);
    end
endtask
    // Apply reset and test the sequence
    initial begin
		reset = 1;
      
		repeat (2) @(posedge clk);
		#1 reset = 0;

	check_phase(6'b001100, 100, 1);
	check_phase(6'b010100, 30, 2);
	check_phase(6'b100001, 100, 3);
	check_phase(6'b100010, 30, 4);
	
	check_lights(6'b001100, 1, 0);
		
	$display("ALL TESTS COMPLETED.");
    $finish;
        end

endmodule
