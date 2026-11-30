`timescale 1ns/1ps

module tb_counter_4bit;
  
  // 1. Testbench driver signals
  logic clk_sig;
  logic rst_sig;
  logic en_sig;
  logic up_down_sig;
  int errors = 0;
  
  // 2. Output monitored from the DUT
  logic [3:0] q_sig;
  
  // 3. Instantiate the 4-bit Up/Down Counter (DUT)
  counter_4bit uut (
    .clk(clk_sig),
    .rst(rst_sig),
    .en(en_sig),
    .up_down(up_down_sig),
    .q(q_sig)
  );
  
  // 4. Generate a 10 ns clock signal
  initial begin
    clk_sig = 0;
    forever #5 clk_sig = ~clk_sig;
  end
  
  // 5. Apply test inputs and verify counter behavior
  initial begin
    
    // Initialize inputs before starting the tests
    rst_sig = 1;
    en_sig = 0;
    up_down_sig = 1;
    
    // Test 1: Verify synchronous reset
    @(posedge clk_sig);
    #1;
    
    if (q_sig !== 4'b0000) begin
      $error("Test 1 Failed: Counter did not reset");
      errors++;
    end else
      $display("Test 1 Passed: Counter reset to 0000");
    
    // Release reset and enable counting
    @(negedge clk_sig);
    rst_sig = 0;
    en_sig = 1;
    up_down_sig = 1;
    
    // Test 2: Verify counting up
    @(posedge clk_sig);
    #1;
    
    if (q_sig !== 4'b0001) begin
      $error("Test 2 Failed: Counter did not count up");
      errors++;
    end else
      $display("Test 2 Passed: Counter = %b", q_sig);
    
    // Test 3: Verify another increment
    @(posedge clk_sig);
    #1;
    
    if (q_sig !== 4'b0010) begin
      $error("Test 3 Failed: Counter did not increment");
      errors++;
    end else
      $display("Test 3 Passed: Counter = %b", q_sig);
    
    // Test 4: Verify that the counter holds when disabled
    @(negedge clk_sig);
    en_sig = 0;
    
    @(posedge clk_sig);
    #1;
    
    if (q_sig !== 4'b0010) begin
      $error("Test 4 Failed: Counter did not hold its value");
      errors++;
    end else
      $display("Test 4 Passed: Counter held its value");
    
    // Test 5: Verify counting down
    @(negedge clk_sig);
    en_sig = 1;
    up_down_sig = 0;
    
    @(posedge clk_sig);
    #1;
    
    if (q_sig !== 4'b0001) begin
      $error("Test 5 Failed: Counter did not count down");
      errors++;
    end else
      $display("Test 5 Passed: Counter = %b", q_sig);
    
    // Test 6: Verify decrementing to zero
    @(posedge clk_sig);
    #1;
    
    if (q_sig !== 4'b0000) begin
      $error("Test 6 Failed: Counter did not reach zero");
      errors++;
    end else
      $display("Test 6 Passed: Counter = %b", q_sig);
    
    // Test 7: Verify down-counting wraparound
    @(posedge clk_sig);
    #1;
    
    if (q_sig !== 4'b1111) begin
      $error("Test 7 Failed: Counter did not wrap to 1111");
      errors++;
    end else
      $display("Test 7 Passed: Counter wrapped to 1111");
    
    // Test 8: Verify up-counting wraparound
    @(negedge clk_sig);
    up_down_sig = 1;
    
    @(posedge clk_sig);
    #1;
    
    if (q_sig !== 4'b0000) begin
      $error("Test 8 Failed: Counter did not wrap to 0000");
      errors++;
    end else
      $display("Test 8 Passed: Counter wrapped to 0000");
    
    // Test 9: Verify reset has priority over enable
    @(negedge clk_sig);
    rst_sig = 1;
    en_sig = 1;
    up_down_sig = 1;
    
    @(posedge clk_sig);
    #1;
    
    if (q_sig !== 4'b0000) begin
      $error("Test 9 Failed: Reset did not override enable");
      errors++;
    end else
      $display("Test 9 Passed: Reset overrides enable");
    
    // Test 10: Verify output does not change between clock edges
    @(negedge clk_sig);
    rst_sig = 0;
    en_sig = 0;
    up_down_sig = 0;
    
    #2;
    
    if (q_sig !== 4'b0000) begin
      $error("Test 10 Failed: Output changed without a clock edge");
      errors++;
    end else
      $display("Test 10 Passed: Output remained unchanged");
    
    // End simulation after all tests are completed
    $display("-----------------------------");
    if (errors == 0)
      $display("ALL TESTS PASSED");
    else
      $display("FAILED TESTS: %0d", errors);
    $display("-----------------------------");
    
    $finish;
  end
  
  // 6. Monitor signal changes throughout the simulation
  initial begin
    $timeformat(-9, 1, " ns", 6);
    $monitor("%t | clk=%b rst=%b en=%b up_down=%b q=%b", $time, clk_sig, rst_sig, en_sig, up_down_sig, q_sig);
  end
  
endmodule
