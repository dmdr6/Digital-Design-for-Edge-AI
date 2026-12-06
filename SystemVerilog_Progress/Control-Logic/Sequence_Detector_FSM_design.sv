`timescale 1ns/1ps

module sequence_detector_1011 (
  input logic clk,			// Clock signal
  input logic rst_n,		// Active-LOW asynchronous reset
  input logic serial_in,	// Serial data input
  output logic detected		// HIGH when sequence 1011 is detected
);
  
  // Define the four FSM states
  typedef enum logic [1:0] {
    S0,		// No bits matched
    S1,		// Matched 1
    S2,		// Matched 10
    S3		// Matched 101
  } state_t;
  
  // Declare the current-state and next-state variables
  state_t state, next_state;
  
  // 1. State Register
  // Updates the current state on every rising clock edge
  // Asynchronous reset returns the FSM to S0
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      state <= S0;
    else
      state <= next_state;
  end
  
  // 2. Next-state logic
  // Determines the next state based on the current state and input
  always_comb begin
    
    // Default assignment prevents unintended latch inference
    next_state = state;
    
    case(state)
      
      // No useful bits have been matched
      S0: begin
        if (serial_in)
          next_state = S1;
        else
          next_state = S0;
      end
      
      // The input sequence currently ends in 1
      S1: begin
        if (serial_in)
          next_state = S1;
        else
          next_state = S2;
      end
      
      // The input sequence currently ends in 10
      S2: begin
        if (serial_in)
          next_state = S3;
        else
          next_state = S0;
      end
      
      // The input sequence currently ends in 101
      S3: begin
        if (serial_in)
          next_state = S1;
        else
          next_state = S2;
      end
      
      // Recover to the initial state if state is invalid
      default: next_state = S0;
      
    endcase
  end
  
  // 3. Output logic
  // Assert detected when the FSM has matched 101
  // and the current input completes the sequence with 1
  always_comb begin
    detected = (state == S3) && serial_in;
  end
  
endmodule
