`timescale 1ns/1ps

module register_file_16x4 (
  input logic 		 clk,		// Clock signal
  input logic 		 we,		// Write enable signal
  input logic [3:0]  wr_addr,	// 4-bit write address
  input logic [3:0]  rd_addr,	// 4-bit read address
  input logic [3:0]  din,		// 4-bit input data
  output logic [3:0] dout		// 4-bit output data
);
  
  // Declare 16 memory locations, each storing 4 bits
  logic [3:0] mem [15:0];
  
  // Executes on every rising edge of the clock
  always_ff @(posedge clk) begin
    
    // If write enable is HIGH, store data at the selected address
    if (we)
      mem[wr_addr] <= din;
    
    // If write enable is LOW, memory contents remain unchanged
  end
  
  // Continuously read data from the selected memory address
  assign dout = mem[rd_addr];
  
endmodule
