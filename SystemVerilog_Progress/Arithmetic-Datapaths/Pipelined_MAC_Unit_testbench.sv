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
