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
