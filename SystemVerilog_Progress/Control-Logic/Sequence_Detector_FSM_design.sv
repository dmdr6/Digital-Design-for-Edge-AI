`timescale 1ns/1ps

module sequence_detector_1011 (
  input logic  clk,			// Clock signal
  input logic  rst_n,		// Active-LOW asynchronous reset
  input logic  serial_in,	// Serial data input
  output logic detected		// HIGH when sequence 1011 is detected
);
