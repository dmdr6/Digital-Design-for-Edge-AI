`timescale 1ns/1ps

module relu_activation #(
  parameter DATA_WIDTH = 8
)(
  input  logic signed [DATA_WIDTH-1:0] data_in,
  output logic signed [DATA_WIDTH-1:0] data_out
);
  
  // 1. Apply the ReLU activation function
  always_comb begin
    if (data_in < 0)
      data_out = '0;
    else
      data_out = data_in;
  end

endmodule
