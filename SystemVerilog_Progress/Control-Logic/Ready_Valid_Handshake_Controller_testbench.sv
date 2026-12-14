`timescale 1ns/1ps

module tb_ready_valid_controller;
  
  // 1. Testbench driver signals
  logic clk_sig;
  logic rst_n_sig;

  logic s_tvalid_sig;
  logic s_tready_sig;
  logic [7:0] s_tdata_sig;

  logic m_tvalid_sig;
  logic m_tready_sig;
  logic [7:0] m_tdata_sig;

  // Error counter
  integer errors;

  // 2. Instantiate the DUT
  ready_valid_controller uut (
    .clk(clk_sig),
    .rst_n(rst_n_sig),
    .s_tvalid(s_tvalid_sig),
    .s_tready(s_tready_sig),
    .s_tdata(s_tdata_sig),
    .m_tvalid(m_tvalid_sig),
    .m_tready(m_tready_sig),
    .m_tdata(m_tdata_sig)
  );

  // 3. Generate a 10 ns clock
  initial begin
    clk_sig = 1'b0;
    forever #5 clk_sig = ~clk_sig;
  end

  // 4. Task to apply inputs and verify buffer behavior
  task automatic check_cycle(
    input logic       valid_in,
    input logic [7:0] data_in,
    input logic       ready_in,
    input logic       expected_ready,
    input logic       expected_valid_before,
    input logic [7:0] expected_data_before,
    input logic       expected_valid_after,
    input logic [7:0] expected_data_after
  );
    begin
      // Drive inputs on the falling clock edge
      @(negedge clk_sig);
      s_tvalid_sig = valid_in;
      s_tdata_sig  = data_in;
      m_tready_sig = ready_in;

      // Allow combinational logic to settle
      #1;

      // Check source ready and current buffer contents
      if (s_tready_sig !== expected_ready ||
          m_tvalid_sig !== expected_valid_before ||
          (expected_valid_before && m_tdata_sig !== expected_data_before)) begin
        $error("FAIL: Incorrect buffer state before clock edge");
        errors++;
      end
      else begin
        $display("PASS: Ready and current buffer state correct");
      end

      // Wait for the rising clock edge
      @(posedge clk_sig);
      #1;

      // Check buffer contents after the clock edge
      if (m_tvalid_sig !== expected_valid_after ||
          (expected_valid_after && m_tdata_sig !== expected_data_after)) begin
        $error("FAIL: Incorrect buffer state after clock edge");
        errors++;
      end
      else begin
        $display("PASS: Buffer updated correctly");
      end
    end
  endtask

  // 5. Apply test inputs and verify behavior
  initial begin
    errors = 0;

    rst_n_sig    = 1'b0;
    s_tvalid_sig = 1'b0;
    s_tdata_sig  = 8'h00;
    m_tready_sig = 1'b0;

    // Apply asynchronous reset
    #2;

    if (m_tvalid_sig !== 1'b0) begin
      $error("FAIL: Buffer did not reset");
      errors++;
    end
    else begin
      $display("PASS: Buffer reset correctly");
    end

    // Release reset
    @(negedge clk_sig);
    rst_n_sig = 1'b1;

    // Test 1: Accept data when buffer is empty
    check_cycle(1'b1, 8'hA5, 1'b0,
                1'b1, 1'b0, 8'h00,
                1'b1, 8'hA5);

    // Test 2: Hold data when receiver is not ready
    check_cycle(1'b1, 8'h3C, 1'b0,
                1'b0, 1'b1, 8'hA5,
                1'b1, 8'hA5);

    // Test 3: Consume old data and accept new data
    check_cycle(1'b1, 8'h3C, 1'b1,
                1'b1, 1'b1, 8'hA5,
                1'b1, 8'h3C);

    // Test 4: Consume data without replacement
    check_cycle(1'b0, 8'h00, 1'b1,
                1'b1, 1'b1, 8'h3C,
                1'b0, 8'h3C);

    // Test 5: Accept new data after buffer becomes empty
    check_cycle(1'b1, 8'h7E, 1'b0,
                1'b1, 1'b0, 8'h3C,
                1'b1, 8'h7E);

    // Test 6: Consume the final data word
    check_cycle(1'b0, 8'h00, 1'b1,
                1'b1, 1'b1, 8'h7E,
                1'b0, 8'h7E);

    // Display final test results
    if (errors == 0)
      $display("ALL TESTS PASSED");
    else
      $display("TESTS FAILED: %0d errors", errors);

    $finish;
  end

  // 6. Monitor signal changes throughout simulation
  initial begin
    $monitor("Time=%0t | S_VALID=%b | S_READY=%b | S_DATA=%h | M_VALID=%b | M_READY=%b | M_DATA=%h",
             $time, s_tvalid_sig, s_tready_sig, s_tdata_sig,
             m_tvalid_sig, m_tready_sig, m_tdata_sig);
  end

endmodule
