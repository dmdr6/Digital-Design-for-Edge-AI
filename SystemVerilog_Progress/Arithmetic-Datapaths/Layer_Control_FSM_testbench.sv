`timescale 1ns/1ps

module tb_layer_controller;

  // 1. Testbench signals
  logic clk;
  logic rst_n;

  logic start;
  logic weight_valid;
  logic mac_done;

  logic weight_req_sig;
  logic mac_start_sig;
  logic result_write_sig;

  logic busy_sig;
  logic done_sig;

  logic [1:0] weight_index_sig;

  integer errors;

  // 2. Instantiate the DUT
  layer_controller #(
    .NUM_ITEMS(4),
    .COUNT_WIDTH(2)
  ) uut (
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .weight_valid(weight_valid),
    .mac_done(mac_done),
    .weight_req(weight_req_sig),
    .mac_start(mac_start_sig),
    .result_write(result_write_sig),
    .busy(busy_sig),
    .done(done_sig),
    .weight_index(weight_index_sig)
  );

  // 3. Generate clock
  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  // 4. Task to check one weight-fetch and MAC transaction
  task automatic service_item(
    input logic [1:0] expected_index
  );
    begin
      // Wait until the controller requests a weight
      while (weight_req_sig !== 1'b1)
        @(negedge clk);

      // Verify current weight index
      if (weight_index_sig !== expected_index) begin
        $error("FAIL: Weight index | Expected=%0d Got=%0d",
               expected_index, weight_index_sig);
        errors++;
      end
      else begin
        $display("PASS: Weight request | Index=%0d",
                 weight_index_sig);
      end

      // Supply the requested weight
      weight_valid = 1'b1;

      @(negedge clk);
      weight_valid = 1'b0;

      // Verify MAC start pulse
      if (mac_start_sig !== 1'b1) begin
        $error("FAIL: MAC start was not asserted");
        errors++;
      end
      else begin
        $display("PASS: MAC start | Index=%0d",
                 expected_index);
      end

      // Allow controller to enter MAC_WAIT
      @(negedge clk);

      // Signal that the MAC operation has completed
      mac_done = 1'b1;

      @(negedge clk);
      mac_done = 1'b0;
    end
  endtask

  // 5. Main test sequence
  initial begin
    errors = 0;

    rst_n = 0;
    start = 0;
    weight_valid = 0;
    mac_done = 0;

    // Test 1: Reset behavior
    #2;

    if (busy_sig !== 1'b0 ||
        done_sig !== 1'b0 ||
        weight_index_sig !== 2'd0) begin
      $error("FAIL: Controller reset");
      errors++;
    end
    else begin
      $display("PASS: Controller reset");
    end

    // Release reset
    @(negedge clk);
    rst_n = 1;

    // Test 2: Start layer processing
    @(negedge clk);
    start = 1;

    @(negedge clk);
    start = 0;

    if (busy_sig !== 1'b1 || weight_req_sig !== 1'b1) begin
      $error("FAIL: Controller did not enter FETCH");
      errors++;
    end
    else begin
      $display("PASS: Controller entered FETCH");
    end

    // Test 3: Process four weight/MAC operations
    service_item(2'd0);
    service_item(2'd1);
    service_item(2'd2);
    service_item(2'd3);

    // Test 4: Verify result write pulse
    if (result_write_sig !== 1'b1) begin
      $error("FAIL: Result write was not asserted");
      errors++;
    end
    else begin
      $display("PASS: Result write asserted");
    end

    // Test 5: Verify completion signal
    @(negedge clk);

    if (done_sig !== 1'b1 || busy_sig !== 1'b0) begin
      $error("FAIL: Controller completion");
      errors++;
    end
    else begin
      $display("PASS: Controller done");
    end

    // Verify return to idle
    @(negedge clk);

    if (done_sig !== 1'b0 || busy_sig !== 1'b0) begin
      $error("FAIL: Controller did not return to IDLE");
      errors++;
    end
    else begin
      $display("PASS: Controller returned to IDLE");
    end

    // 6. Test summary
    if (errors == 0)
      $display("ALL CONTROLLER TESTS PASSED");
    else
      $display("CONTROLLER TESTS FAILED: %0d errors", errors);

    $finish;
  end

  // 7. Monitor controller activity
  initial begin
    $monitor("Time=%0t | WEIGHT_REQ=%b | INDEX=%0d | MAC_START=%b | MAC_DONE=%b | WRITE=%b | BUSY=%b | DONE=%b",
      $time, weight_req_sig, weight_index_sig,
      mac_start_sig, mac_done, result_write_sig,
      busy_sig, done_sig
    );
  end

endmodule
