`timescale 1ns/1ps

module tb_relu_activation;
  
  // 1. Testbench signals
  logic signed [7:0] data_in_sig;
  logic signed [7:0] data_out_sig;
  
  integer errors;

  // 2. Instantiate the DUT
  relu_activation #(
    .DATA_WIDTH(8)
  ) uut (
    .data_in(data_in_sig),
    .data_out(data_out_sig)
  );

  // 3. Task to test ReLU behavior
  task automatic check_relu(
    input logic signed [7:0] input_value,
    input logic signed [7:0] expected_value
  );
    begin
      data_in_sig = input_value;
      #1;

      if (data_out_sig !== expected_value) begin
        $error("FAIL: Input=%0d Expected=%0d Got=%0d",
               input_value, expected_value, data_out_sig);
        errors++;
      end
      else begin
        $display("PASS: Input=%0d Output=%0d",
                 input_value, data_out_sig);
      end
    end
  endtask

  // 4. Apply test cases
  initial begin
    errors = 0;
    data_in_sig = 0;

    // Test 1: Negative values become zero
    check_relu(-8'sd100, 8'sd0);
    check_relu(-8'sd25,  8'sd0);
    check_relu(-8'sd1,   8'sd0);

    // Test 2: Zero remains zero
    check_relu(8'sd0, 8'sd0);

    // Test 3: Positive values pass through
    check_relu(8'sd1,   8'sd1);
    check_relu(8'sd25,  8'sd25);
    check_relu(8'sd100, 8'sd100);
    check_relu(8'sh7F,  8'sh7F);

    // Test 4: Most negative 8-bit signed value
    check_relu(8'sh80, 8'sd0);

    // 5. Test summary
    if (errors == 0)
      $display("ALL RELU TESTS PASSED");
    else
      $display("RELU TESTS FAILED: %0d errors", errors);

    $finish;
  end
  
  // 6. Monitor signal changes
  initial begin
    $monitor("Time=%0t | Input=%0d | Output=%0d", $time, data_in_sig, data_out_sig);
  end

endmodule
