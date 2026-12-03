`timescale 1ns/1ps

module tb_register_file_16x4;
  
  // 1. Testbench driver signals
  logic 	  clk_sig;
  logic  	  we_sig;
  logic [3:0] wr_addr_sig;
  logic [3:0] rd_addr_sig;
  logic [3:0] din_sig;
  
  // 2. Output monitored from the DUT
  logic [3:0] dout_sig;
  
  integer errors = 0;
  
  // 3. Instantiate the 16 x 4 Register File (DUT)
  register_file_16x4 uut (
    .clk(clk_sig),
    .we(we_sig),
    .wr_addr(wr_addr_sig),
    .rd_addr(rd_addr_sig),
    .din(din_sig),
    .dout(dout_sig)
  );
  
  // 4. Generate a 10 ns clock signal
  initial begin
    clk_sig = 0;
    forever #5 clk_sig = ~clk_sig;
  end
  
  // 5. Apply test inputs and verify memory behavior
  initial begin
    
    // Initialize inputs before starting the tests
    we_sig = 0;
    wr_addr_sig = 0;
    rd_addr_sig = 0;
    din_sig = 0;
    
    // Test 1: Write data to memory address 3
    @(negedge clk_sig);
    we_sig = 1;
    wr_addr_sig = 4'd3;
    din_sig = 4'b1010;
    
    @(posedge clk_sig);
    #1;
    
    // Disable writing and select address 3 for reading
    @(negedge clk_sig);
    we_sig = 0;
    rd_addr_sig = 4'd3;
    #1;
    
    if (dout_sig !== 4'b1010) begin
      $error("Test 1 Failed: Data was not stored correctly");
      errors++;
    end else
      $display("Test 1 Passed: Address 3 contains %b", dout_sig);
    
    // Test 2: Write a different value to memory address 5
    @(negedge clk_sig);
    we_sig = 1;
    wr_addr_sig = 4'd5;
    din_sig = 4'b1100;
    
    @(posedge clk_sig);
    #1;
    
    // Read address 5
    @(negedge clk_sig);
    we_sig = 0;
    rd_addr_sig = 4'd5;
    #1;
    
    if (dout_sig !== 4'b1100) begin
      $error("Test 2 Failed: Second memory location was incorrect");
      errors++;
    end else
      $display("Test 2 Passed: Address 5 contains %b", dout_sig);
    
    // Test 3: Verify that address 3 still contains its original data
    rd_addr_sig = 4'd3;
    #1;
    
    if (dout_sig !== 4'b1010) begin
      $error("Test 3 Failed: Address 3 data was changed");
      errors++;
    end else
      $display("Test 3 Passed: Address 3 retained its data");
    
    // Test 4: Verify that writing is disabled when we = 0
    @(negedge clk_sig);
    we_sig = 0;
    wr_addr_sig = 4'd3;
    din_sig = 4'b0001;
    
    @(posedge clk_sig);
    #1;
    
    // Read address 3 again
    rd_addr_sig = 4'd3;
    #1;
    
    if (dout_sig !== 4'b1010) begin
      $error("Test 4 Failed: Memory changed while write was disabled");
      errors++;
    end else
      $display("Test 4 Passed: Memory ignored write while disabled");
    
    // Test 5: Overwrite the data at memory address 3
    @(negedge clk_sig);
    we_sig = 1;
    wr_addr_sig = 4'd3;
    din_sig = 4'b0111;
    
    @(posedge clk_sig);
    #1;
    
    // Disable writing and read address 3
    @(negedge clk_sig);
    we_sig = 0;
    rd_addr_sig = 4'd3;
    #1;
    
    if (dout_sig !== 4'b0111) begin
      $error("Test 5 Failed: Memory location was not overwritten");
      errors++;
    end else
      $display("Test 5 Passed: Address 3 overwritten correctly");
    
    // Test 6: Verify that address 5 was not affected
    rd_addr_sig = 4'd5;
    #1;
    
    if (dout_sig !== 4'b1100) begin
      $error("Test 6 Failed: Another memory location was changed");
      errors++;
    end else
      $display("Test 6 Passed: Address 5 retained its data");
    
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
  // Displays clock, write enable, addresses, and data
  initial begin
    $timeformat(-9, 1, " ns", 6);
    $monitor("%t | clk=%b we=%b wr_addr=%d rd_addr=%d din=%b dout=%b", $time, clk_sig, we_sig, wr_addr_sig, rd_addr_sig, din_sig, dout_sig);
  end
  
endmodule
