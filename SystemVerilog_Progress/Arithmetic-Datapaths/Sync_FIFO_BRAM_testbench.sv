`timescale 1ns/1ps

module tb_sync_fifo;

  // 1. Testbench signals
  logic clk;
  logic rst_n;

  logic wr_en;
  logic rd_en;

  logic [7:0] din_sig;
  logic [7:0] dout_sig;

  logic full_sig;
  logic empty_sig;
  logic rd_valid_sig;

  logic [4:0] count_sig;

  integer errors;
  integer i;

  // 2. Instantiate the DUT
  sync_fifo #(
    .DATA_WIDTH(8),
    .ADDR_WIDTH(4),
    .DEPTH(16)
  ) uut (
    .clk(clk),
    .rst_n(rst_n),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .din(din_sig),
    .dout(dout_sig),
    .full(full_sig),
    .empty(empty_sig),
    .rd_valid(rd_valid_sig),
    .count(count_sig)
  );

  // 3. Generate clock
  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  // 4. Task to write one value into the FIFO
  task automatic push(input logic [7:0] value);
    begin
      @(negedge clk);
      wr_en = 1'b1;
      rd_en = 1'b0;
      din_sig = value;

      @(posedge clk);
      #1;
    end
  endtask

  // 5. Task to read and verify one FIFO value
  task automatic pop(input logic [7:0] expected_value);
    begin
      @(negedge clk);
      wr_en = 1'b0;
      rd_en = 1'b1;

      @(posedge clk);
      #1;

      if (rd_valid_sig !== 1'b1) begin
        $error("FAIL: Read valid was not asserted");
        errors++;
      end
      else if (dout_sig !== expected_value) begin
        $error("FAIL: Expected=%h Got=%h",
               expected_value, dout_sig);
        errors++;
      end
      else begin
        $display("PASS: FIFO READ | Data=%h", dout_sig);
      end
    end
  endtask

  // 6. Main test sequence
  initial begin
    errors = 0;

    rst_n = 0;
    wr_en = 0;
    rd_en = 0;
    din_sig = 0;

    // Test 1: Reset behavior
    #2;

    if (empty_sig !== 1'b1 || full_sig !== 1'b0 ||
        count_sig !== 5'd0) begin
      $error("FAIL: FIFO reset status");
      errors++;
    end
    else begin
      $display("PASS: FIFO reset status");
    end

    @(negedge clk);
    rst_n = 1;

    // Test 2: Write three values
    push(8'h11);
    push(8'h22);
    push(8'h33);

    if (count_sig !== 5'd3) begin
      $error("FAIL: Count after three writes");
      errors++;
    end
    else begin
      $display("PASS: Count after three writes");
    end

    // Test 3: Read values in FIFO order
    pop(8'h11);
    pop(8'h22);
    pop(8'h33);

    if (empty_sig !== 1'b1 || count_sig !== 5'd0) begin
      $error("FAIL: FIFO empty status");
      errors++;
    end
    else begin
      $display("PASS: FIFO empty status");
    end

    // Test 4: Attempt to read from an empty FIFO
    @(negedge clk);
    wr_en = 0;
    rd_en = 1;

    @(posedge clk);
    #1;

    if (rd_valid_sig !== 1'b0 || count_sig !== 5'd0) begin
      $error("FAIL: Empty FIFO read protection");
      errors++;
    end
    else begin
      $display("PASS: Empty FIFO read protection");
    end

    // Test 5: Fill all 16 FIFO entries
    @(negedge clk);
    rd_en = 0;

    for (i = 0; i < 16; i = i + 1)
      push(i);

    if (full_sig !== 1'b1 || count_sig !== 5'd16) begin
      $error("FAIL: FIFO full status");
      errors++;
    end
    else begin
      $display("PASS: FIFO full status");
    end

    // Test 6: Attempt to write while FIFO is full
    @(negedge clk);
    wr_en = 1;
    rd_en = 0;
    din_sig = 8'hEE;

    @(posedge clk);
    #1;

    if (count_sig !== 5'd16 || full_sig !== 1'b1) begin
      $error("FAIL: Full FIFO write protection");
      errors++;
    end
    else begin
      $display("PASS: Full FIFO write protection");
    end

    // Test 7: Simultaneous read and write while full
    // Read the oldest value (0) and write a replacement (AA)
    @(negedge clk);
    wr_en = 1;
    rd_en = 1;
    din_sig = 8'hAA;

    @(posedge clk);
    #1;
    if (rd_valid_sig !== 1'b1 || dout_sig !== 8'h00 ||
        count_sig !== 5'd16) begin
      $error("FAIL: Simultaneous read/write while full");
      errors++;
    end
    else begin
      $display("PASS: Simultaneous read/write while full");
    end

    // Test 8: Verify remaining FIFO order
    // Expected values: 1 through 15, followed by AA
    for (i = 1; i < 16; i = i + 1)
      pop(i);

    pop(8'hAA);

    if (empty_sig !== 1'b1 || count_sig !== 5'd0) begin
      $error("FAIL: Final FIFO empty status");
      errors++;
    end
    else begin
      $display("PASS: Final FIFO empty status");
    end

    // 9. Test summary
    if (errors == 0)
      $display("ALL TESTS PASSED");
    else
      $display("TESTS FAILED: %0d errors", errors);

    $finish;
  end

  // 10. Monitor FIFO activity
  initial begin
    $monitor(
      "Time=%0t | WR=%b | RD=%b | DIN=%h | DOUT=%h | COUNT=%0d | FULL=%b | EMPTY=%b | RD_VALID=%b",
      $time, wr_en, rd_en, din_sig, dout_sig,
      count_sig, full_sig, empty_sig, rd_valid_sig
    );
  end

endmodule
