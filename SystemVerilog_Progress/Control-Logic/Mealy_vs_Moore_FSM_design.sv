`timescale 1ns/1ps

// MEALY FSM: Sequence detector for 1011
module sequence_detector_mealy (
  input  logic clk,
  input  logic rst_n,
  input  logic serial_in,
  output logic detected
);
  
  typedef enum logic [1:0] {
    S0, S1, S2, S3
  } state_t;
  
  state_t state, next_state;
  
  // 1. State register
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      state <= S0;
    else
      state <= next_state;
  end
  
  // 2. Next-state logic
  always_comb begin
    next_state = state;
    
    case (state)
      S0:      next_state = state_t'(serial_in ? S1 : S0);
      S1:      next_state = state_t'(serial_in ? S1 : S2);
      S2:      next_state = state_t'(serial_in ? S3 : S0);
      S3:      next_state = state_t'(serial_in ? S1 : S2);
      default: next_state = S0;
    endcase
  end
  
  // 3. Mealy output logic
  always_comb begin
    detected = (state == S3) && serial_in;
  end

endmodule

// MOORE FSM: Sequence detector for 1011
module sequence_detector_moore (
  input  logic clk,
  input  logic rst_n,
  input  logic serial_in,
  output logic detected
);
  
  typedef enum logic [2:0] {
    S0, S1, S2, S3, S4
  } state_t;
  
  state_t state, next_state;
  
  // 1. State register
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      state <= S0;
    else
      state <= next_state;
  end
  
  // 2. Next-state logic
  always_comb begin
    next_state = state;
    
    case (state)
      S0:      next_state = state_t'(serial_in ? S1 : S0);
      S1:      next_state = state_t'(serial_in ? S1 : S2);
      S2:      next_state = state_t'(serial_in ? S3 : S0);
      S3:      next_state = state_t'(serial_in ? S4 : S2);
      S4:      next_state = state_t'(serial_in ? S1 : S2);
      default: next_state = S0;
    endcase
  end
  
  // 3. Moore output logic
  always_comb begin
    detected = (state == S4);
  end

endmodule
