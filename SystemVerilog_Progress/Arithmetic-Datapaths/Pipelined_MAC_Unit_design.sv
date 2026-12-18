`timescale 1ns/1ps

module pipelined_mac (
  input  logic clk,
  input  logic rst_n,
  input  logic clear,
  input  logic enable,
  
  input  logic signed [7:0] x,
  input  logic signed [7:0] w,
  
  output logic signed [31:0] accumulator
);
  
  // 1. Pipeline register for the multiplication result
  logic signed [15:0] product_stage1;

  // 2. Pipeline control register
  logic valid_stage1;

  // 3. Pipeline Stage 1: Signed multiplication
  // Multiply x and w, then register the 16-bit result
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      product_stage1 <= 16'sd0;
      valid_stage1   <= 1'b0;
    end
    else begin
      valid_stage1 <= enable;
      
      if (enable)
        product_stage1 <= x * w;
    end
  end
  
  // 4. Pipeline Stage 2: Accumulation
  // Add the registered product to the running accumulator
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      accumulator <= 32'sd0;
    else if (clear)
      accumulator <= 32'sd0;
    else if (valid_stage1)
      accumulator <= accumulator + product_stage1;
  end

endmodule
