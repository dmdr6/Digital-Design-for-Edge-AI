`timescale 1ns/1ps

module tb_q4_4_arithmetic;
  
  // 1. Testbench driver signals
  logic signed [7:0] a_sig;
  logic signed [7:0] b_sig;

  // 2. Outputs monitored from DUT
  logic signed [7:0] sum_sig;
  logic signed [7:0] product_sig;
  
  // Error counter
  integer errors;

  // 3. Instantiate the DUT
  q4_4_arithmetic uut (
    .a(a_sig),
    .b(b_sig),
    .sum(sum_sig),
    .product(product_sig)
  );

  // 4. Task to apply inputs and verify arithmetic results
  task automatic check_result(
    input logic signed [7:0] a_value,
    input logic signed [7:0] b_value,
    input logic signed [7:0] expected_sum,
    input logic signed [7:0] expected_product
  );
    begin
      // Apply input values
      a_sig = a_value;
      b_sig = b_value;

      // Allow combinational logic to settle
      #1;

      // Check addition result
      if (sum_sig !== expected_sum) begin
        $error("FAIL: SUM | A=%h B=%h Expected=%h Got=%h",
               a_sig, b_sig, expected_sum, sum_sig);
        errors++;
      end
      else begin
        $display("PASS: SUM | A=%h B=%h Result=%h",
                 a_sig, b_sig, sum_sig);
      end

      // Check multiplication result
      if (product_sig !== expected_product) begin
        $error("FAIL: PRODUCT | A=%h B=%h Expected=%h Got=%h",
               a_sig, b_sig, expected_product, product_sig);
        errors++;
      end
      else begin
        $display("PASS: PRODUCT | A=%h B=%h Result=%h",
                 a_sig, b_sig, product_sig);
      end
    end
  endtask

  // 5. Apply test inputs and verify behavior
  initial begin
    errors = 0;

    // Initialize inputs
    a_sig = 8'h00;
    b_sig = 8'h00;

    // Test 1: Normal positive arithmetic
    // 1.5 + 2.0 = 3.5
    // 1.5 * 2.0 = 3.0
    check_result(8'h18, 8'h20, 8'h38, 8'h30);

    // Test 2: Positive overflow
    // 7.0 + 2.0 exceeds maximum Q4.4 value
    // 7.0 * 2.0 also exceeds maximum
    check_result(8'h70, 8'h20, 8'h7F, 8'h7F);

    // Test 3: Negative input
    // -8.0 + 1.0 = -7.0
    // -8.0 * 1.0 = -8.0
    check_result(8'h80, 8'h10, 8'h90, 8'h80);

    // Test 4: Negative multiplication overflow
    // -8.0 + 2.0 = -6.0
    // -8.0 * 2.0 = -16.0, saturated to -8.0
    check_result(8'h80, 8'h20, 8'hA0, 8'h80);

    // Test 5: Fractional multiplication
    // -1.0 + 0.5 = -0.5
    // -1.0 * 0.5 = -0.5
    check_result(8'hF0, 8'h08, 8'hF8, 8'hF8);

    // Test 6: Negative addition overflow
    // -8.0 + -2.0 = -10.0, saturated to -8.0
    // -8.0 * -2.0 = 16.0, saturated to 7.9375
    check_result(8'h80, 8'hE0, 8'h80, 8'h7F);

    // Display final test results
    if (errors == 0)
      $display("ALL TESTS PASSED");
    else
      $display("TESTS FAILED: %0d errors", errors);

    $finish;
  end

  // 6. Monitor signal changes throughout simulation
  initial begin
    $monitor("Time=%0t | A=%h | B=%h | SUM=%h | PRODUCT=%h",
             $time, a_sig, b_sig, sum_sig, product_sig);
  end

endmodule
