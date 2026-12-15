`timescale 1ns/1ps

module q4_4_arithmetic (
  input  logic signed [7:0] a,        // First Q4.4 input
  input  logic signed [7:0] b,        // Second Q4.4 input
  output logic signed [7:0] sum,      // Saturated addition result
  output logic signed [7:0] product   // Saturated multiplication result
);
  
  // Declare wider signed intermediate values
  logic signed [8:0]  sum_ext;
  logic signed [15:0] product_full;
  logic signed [15:0] product_scaled;
  
  // 1. Calculate the full-precision addition
  // Extend both inputs to 9 bits to detect overflow
  assign sum_ext =  $signed({a[7], a}) + $signed({b[7], b});
  
  // 2. Calculate the full-precision multiplication
  // Two 8-bit signed values produce a 16-bit signed product
  assign product_full = a * b;

  // Convert the Q8.8 product back to Q4.4
  // Arithmetic right shift removes four fractional bits
  assign product_scaled = product_full >>> 4;
  
  // 3. Saturating addition logic
  always_comb begin
    
    // If addition exceeds the maximum positive value
    if (sum_ext > 9'sd127)
      sum = 8'sh7F;
    
    // If addition exceeds the minimum negative value
    else if (sum_ext < -9'sd128)
      sum = 8'sh80;
    
    // Otherwise, store the normal addition result
    else
      sum = sum_ext[7:0];
  
  end
  
  // 4. Saturating multiplication logic
  always_comb begin
    
    // If multiplication exceeds the maximum positive value
    if (product_scaled > 16'sd127)
      product = 8'sh7F;
    
    // If multiplication exceeds the minimum negative value
    else if (product_scaled < -16'sd128)
      product = 8'sh80;
    
    // Otherwise, store the normal multiplication result
    else
      product = product_scaled[7:0];
  end

endmodule
