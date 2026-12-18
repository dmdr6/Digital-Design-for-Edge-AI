`timescale 1ns/1ps

module tb_pipelined_mac;

  // 1. Testbench signals
  logic clk;
  logic rst_n;
  logic clear;
  logic enable;

  logic signed [7:0] x_sig;
  logic signed [7:0] w_sig;

  logic signed [31:0] accumulator_sig;

  integer errors;

  // 2. Instantiate the DUT
  pipelined_mac uut (
    .clk(clk),
    .rst_n(rst_n),
    .clear(clear),
    .enable(enable),
    .x(x_sig),
    .w(w_sig),
    .accumulator(accumulator_sig)
  );

  // 3. Generate clock
  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  // 4. Task to check accumulator result
  task automatic check_accumulator(
    input logic signed [31:0] expected_value,
    input string test_name
  );
    begin
      if (accumulator_sig !== expected_value) begin
        $error("FAIL: %s | Expected=%0d Got=%0d",
               test_name, expected_value, accumulator_sig);
        errors++;
      end
      else begin
        $display("PASS: %s | Accumulator=%0d",
                 test_name, accumulator_sig);
      end
    end
  endtask

  // 5. Apply inputs and verify pipeline behavior
  initial begin
    errors = 0;

    rst_n = 0;
    clear = 0;
    enable = 0;
    x_sig = 0;
    w_sig = 0;

    // Apply asynchronous reset
    #2;
    check_accumulator(32'sd0, "Reset");

    @(negedge clk);
    rst_n = 1;

    // Test 1: Multiply 3 * 4 = 12
    @(negedge clk);
    enable = 1;
    x_sig = 8'sd3;
    w_sig = 8'sd4;

    @(posedge clk);
    #1;
    check_accumulator(32'sd0, "First product in pipeline");

    @(posedge clk);
    #1;
    check_accumulator(32'sd12, "First MAC operation");

    // Test 2: Multiply 5 * 6 = 30
    @(negedge clk);
    x_sig = 8'sd5;
    w_sig = 8'sd6;

    @(posedge clk);
    #1;
    check_accumulator(32'sd24, "Previous product accumulated");

    @(posedge clk);
    #1;
    check_accumulator(32'sd54, "Second MAC operation");

    // Test 3: Disable new input
    @(negedge clk);
    enable = 0;
    x_sig = 8'sd10;
    w_sig = 8'sd10;

    @(posedge clk);
    #1;
    check_accumulator(32'sd84, "Pending product accumulated");

    @(posedge clk);
    #1;
    check_accumulator(32'sd84, "Pipeline idle");

    // Test 4: Negative multiplication: -3 * 4 = -12
    @(negedge clk);
    enable = 1;
    x_sig = -8'sd3;
    w_sig = 8'sd4;

    @(posedge clk);
    #1;
    check_accumulator(32'sd84, "Negative product in pipeline");

    @(posedge clk);
    #1;
    check_accumulator(32'sd72, "Negative MAC operation");

    // Test 5: Clear accumulator
    @(negedge clk);
    clear = 1;
    enable = 0;

    @(posedge clk);
    #1;
    check_accumulator(32'sd0, "Accumulator clear");

    @(negedge clk);
    clear = 0;

    // Test 6: Accumulate 7 * 8 = 56
    @(negedge clk);
    enable = 1;
    x_sig = 8'sd7;
    w_sig = 8'sd8;

    @(posedge clk);
    #1;
    check_accumulator(32'sd0, "Final product in pipeline");

    @(posedge clk);
    #1;
    check_accumulator(32'sd56, "Final MAC operation");

    // Test summary
    if (errors == 0)
      $display("ALL TESTS PASSED");
    else
      $display("TESTS FAILED: %0d errors", errors);

    $finish;
  end

  // 6. Monitor signals
  initial begin
    $monitor(
      "Time=%0t | X=%0d | W=%0d | Product=%0d | Valid=%b | ACC=%0d",
      $time, x_sig, w_sig,
      uut.product_stage1,
      uut.valid_stage1,
      accumulator_sig
    );
  end

endmodule
