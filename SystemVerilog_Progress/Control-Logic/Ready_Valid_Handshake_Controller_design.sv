`timescale 1ns/1ps

module ready_valid_controller (
  input  logic       clk,          // Clock signal
  input  logic       rst_n,        // Active-LOW asynchronous reset
  
  // Source interface
  input  logic       s_tvalid,     // Source has valid data
  output logic       s_tready,     // Buffer can accept data
  input  logic [7:0] s_tdata,      // Incoming data

  // Destination interface
  output logic       m_tvalid,     // Buffer contains valid data
  input  logic       m_tready,     // Destination can accept data
  output logic [7:0] m_tdata       // Stored data
);
  
  // 1. Ready logic
  // Buffer can accept data if it is empty
  // OR if the current data is being accepted by the destination
  assign s_tready = !m_tvalid || m_tready;

  // 2. Buffer state and data register
  always_ff @(posedge clk or negedge rst_n) begin
    
    // Asynchronous reset clears the valid flag
    if (!rst_n) begin
      m_tvalid <= 1'b0;
    end
    
    // Update buffer when it can accept new data
    else if (s_tready) begin
      
      // Store whether new data is available
      m_tvalid <= s_tvalid;
      
      // If source provides valid data, store it
      if (s_tvalid)
        m_tdata <= s_tdata;
    end
    
    // If buffer cannot accept data, hold its contents
  end

endmodule
