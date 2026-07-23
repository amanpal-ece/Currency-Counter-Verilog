module tb_currency_counter; 
    reg clk; 
    reg rst; 
    reg pulse_in; 
    wire [15:0] count; 

    // Instantiate Unit Under Test (UUT)
    currency_counter uut ( 
        .clk(clk), 
        .rst(rst), 
        .pulse_in(pulse_in), 
        .count(count) 
    ); 
// Clock Generation (100MHz / Period = 10ns)
    always #5 clk = ~clk; 

    initial begin 
        // Signal Initialization
        clk = 0; 
        rst = 1; 
        pulse_in = 0; 

        // Apply Reset
        #20 rst = 0; 

        // Test 1: Single clean pulse
        #10 pulse_in = 1; 
        #10 pulse_in = 0; 

        // Test 2: Multiple consecutive pulses
        repeat(5) begin 
            #20 pulse_in = 1; 
            #10 pulse_in = 0; 
        end 

        // Test 3: Noisy signal test (Glitch filter check)
        #20 pulse_in = 1; 
        #2  pulse_in = 0; 
        #2  pulse_in = 1; 
        #10 pulse_in = 0; 

        // Finish simulation
        #100;
        $display("Final Counter Value: %d", count);
  $finish; 
    end 

    // Optional: Monitor signals in simulator terminal
    initial begin
        $monitor("Time=%0t | rst=%b | pulse_in=%b | count=%d", $time, rst, pulse_in, count);
    end

endmodule
