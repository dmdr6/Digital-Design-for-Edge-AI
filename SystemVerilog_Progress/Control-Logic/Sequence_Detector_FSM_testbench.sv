`timescale 1ns/1ps

module tb_sequence_detector_1011;
  
  // 1. Testbench driver signals
  logic clk_sig;
  logic rst_n_sig;
  logic serial_in_sig;
  
  // 2. Output monitored from DUT
  logic detected_sig;
  
  // Error counter
  integer errors;
  
  // 3. Instantiate the DUT
  sequence_detector_1011 uut (
    .clk(clk_sig),
    .rst_n(rst_n_sig),
    .serial_in(serial_in_sig),
    .detected(detected_sig)
  );
  
  // 4. Generate a 10 ns clock
  initial begin
    clk_sig = 1'b0;
    forever #5 clk_sig = ~clk_sig;
  end
  
  // 5. Task to apply one input bit and check the output
  task automatic send_bit(
    input logic bit_value,
    input logic expected_value
  );
    
    begin
      // Drive input away from the rising clock edge
      @(negedge clk_sig);
      serial_in_sig = bit_value;
      
      // Allow combinational output to settle
      #1;
      
      // Check detection before the next rising edge
      if (detected_sig !== expected_value) begin
        $error("FAIL: Input=%b, Expected detected=%b, Got=%b", bit_value, expected_value, detected_sig);
        errors++;
      end
      else begin
        $display("PASS: Input=%b, Detected=%b", bit_value, detected_sig);
      end
      
      // Allow the FSM to update its state
      @(posedge clk_sig);
      #1;
    end
  endtask
  
  // 6. Apply test inputs and verify behavior
  initial begin
    errors = 0;
    rst_n_sig = 1'b0;
    serial_in_sig = 1'b0;
    
    // Apply asynchronous reset
    #2;
    if (uut.state !== uut.S0) begin
      $error("FAIL: FSM did not reset to S0");
      errors++;
    end
    else begin
      $display("PASS: FSM reset to S0");
    end
    
    // Release reset
    @(negedge clk_sig);
    rst_n_sig = 1'b1;
    
    // Test 1: Incomplete sequence 101
    send_bit(1'b1, 1'b0);
    send_bit(1'b0, 1'b0);
    send_bit(1'b1, 1'b0);
    
    // Test 2: Complete sequence 1011
    send_bit(1'b1, 1'b1);
    
    // Test 3: Non-matching input sequence
    send_bit(1'b0, 1'b0);
    send_bit(1'b0, 1'b0);
    
    // Test 4: Detect another 1011
    send_bit(1'b1, 1'b0);
    send_bit(1'b0, 1'b0);
    send_bit(1'b1, 1'b0);
    send_bit(1'b1, 1'b1);
    
    // Test 5: Overlapping detection
    // Continue the input stream to test overlapping sequence detection
    // The final 1011 pattern is detected on the last input bit
    send_bit(1'b0, 1'b0);
    send_bit(1'b1, 1'b0);
    send_bit(1'b0, 1'b0);
    send_bit(1'b1, 1'b0);
    send_bit(1'b1, 1'b1);
    
    // Display final test results
    if (errors == 0)
      $display("ALL TESTS PASSED");
    else
      $display("TESTS FAILED: %0d errors", errors);
    
    $finish;
  end
  
  // 7. Monitor signal changes throughout simulation
  initial begin
    $monitor("Time=%0t | Reset=%b | Serial In=%b | Detected=%b", $time, rst_n_sig, serial_in_sig, detected_sig);
  end

endmodule
