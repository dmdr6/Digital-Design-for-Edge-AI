`timescale 1ns/1ps

module tb_mealy_vs_moore;
  
  // 1. Testbench driver signals
  logic clk_sig;
  logic rst_n_sig;
  logic serial_in_sig;
  
  // 2. Outputs monitored from both DUTs
  logic mealy_detected_sig;
  logic moore_detected_sig;
  
  // Error counter
  integer errors;
  
  // 3. Instantiate the Mealy FSM
  sequence_detector_mealy mealy_uut (
    .clk(clk_sig),
    .rst_n(rst_n_sig),
    .serial_in(serial_in_sig),
    .detected(mealy_detected_sig)
  );
  
  // Instantiate the Moore FSM
  sequence_detector_moore moore_uut (
    .clk(clk_sig),
    .rst_n(rst_n_sig),
    .serial_in(serial_in_sig),
    .detected(moore_detected_sig)
  );
  
  // 4. Generate a 10 ns clock
  initial begin
    clk_sig = 1'b0;
    forever #5 clk_sig = ~clk_sig;
  end
  
  // 5. Task to apply one bit and check both outputs
  task automatic send_bit(
    input logic bit_value,
    input logic expected_mealy,
    input logic expected_moore
  );
    begin
      // Drive input on the falling clock edge
      @(negedge clk_sig);
      serial_in_sig = bit_value;
      
      // Allow combinational logic to settle
      #1;
      
      // Check Mealy output before the rising edge
      if (mealy_detected_sig !== expected_mealy) begin
        $error("FAIL: Mealy expected=%b, got=%b", expected_mealy, mealy_detected_sig);
        errors++;
      end
      else begin
        $display("PASS: Mealy output=%b", mealy_detected_sig);
      end
      
      // Wait for the FSM state registers to update
      @(posedge clk_sig);
      #1;
      
      // Check Moore output after the rising edge
      if (moore_detected_sig !== expected_moore) begin
        $error("FAIL: Moore expected=%b, got=%b", expected_moore, moore_detected_sig);
        errors++;
      end
      else begin
        $display("PASS: Moore output=%b", moore_detected_sig);
      end
    end
  endtask
  
  // 6. Apply test inputs and verify behavior
  initial begin
    errors = 0;
    rst_n_sig = 1'b0;
    serial_in_sig = 1'b0;
    
    // Apply asynchronous reset
    #2;
    
    if (mealy_uut.state !== mealy_uut.S0 || moore_uut.state !== moore_uut.S0) begin
      $error("FAIL: FSM reset");
      errors++;
    end
    else begin
      $display("PASS: Both FSMs reset to S0");
    end
    
    // Release reset
    @(negedge clk_sig);
    rst_n_sig = 1'b1;
    
    // Test 1: Input sequence 1011
    send_bit(1'b1, 1'b0, 1'b0);
    send_bit(1'b0, 1'b0, 1'b0);
    send_bit(1'b1, 1'b0, 1'b0);
    send_bit(1'b1, 1'b1, 1'b1);
    
    // Test 2: Next input clears the detection output
    send_bit(1'b0, 1'b0, 1'b0);
    
    // Test 3: Detect another 1011
    send_bit(1'b1, 1'b0, 1'b0);
    send_bit(1'b0, 1'b0, 1'b0);
    send_bit(1'b1, 1'b0, 1'b0);
    send_bit(1'b1, 1'b1, 1'b1);
    
    // Display final test results
    if (errors == 0)
      $display("ALL TESTS PASSED");
    else
      $display("TESTS FAILED: %0d errors", errors);
    
    $finish;
  end
  
  // 7. Monitor signal changes throughout simulation
  initial begin
    $monitor("Time=%0t | Input=%b | Mealy=%b | Moore=%b", $time, serial_in_sig, mealy_detected_sig, moore_detected_sig);
  end

endmodule
