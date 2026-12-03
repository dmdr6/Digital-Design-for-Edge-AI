`timescale 1ns/1ps

module tb_register_file_16x4;
  
  // 1. Testbench driver signals
  logic 	  clk_sig;
  logic 	  we_sig;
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
