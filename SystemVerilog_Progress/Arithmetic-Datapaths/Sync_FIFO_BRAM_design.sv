`timescale 1ns/1ps

module sync_fifo #(
  parameter DATA_WIDTH = 8,
  parameter ADDR_WIDTH = 4,
  parameter DEPTH = (1 << ADDR_WIDTH)
)(
  input  logic clk,
  input  logic rst_n,

  input  logic wr_en,
  input  logic rd_en,

  input  logic [DATA_WIDTH-1:0] din,
  output logic [DATA_WIDTH-1:0] dout,

  output logic full,
  output logic empty,
  output logic rd_valid,

  output logic [ADDR_WIDTH:0] count
);
  
  // 1. Declare FIFO memory
  // Do not reset the memory array; this supports BRAM inference
  logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

  // 2. Declare read and write pointers
  logic [ADDR_WIDTH-1:0] wr_ptr;
  logic [ADDR_WIDTH-1:0] rd_ptr;

  // 3. Declare internal control signals
  logic write_accept;
  logic read_accept;

  // 4. Generate FIFO status flags
  assign empty = (count == 0);
  assign full  = (count == DEPTH);

  // 5. Determine accepted read and write operations
  assign read_accept = rd_en && !empty;

  // Allow a write when full if a read happens simultaneously
  assign write_accept = wr_en && (!full || read_accept);

  // 6. FIFO memory write operation
  // Synchronous write supports BRAM inference
  always_ff @(posedge clk) begin
    if (write_accept)
      mem[wr_ptr] <= din;
  end

  // 7. FIFO memory read operation
  // Registered synchronous read supports BRAM inference
  always_ff @(posedge clk) begin
    if (read_accept)
      dout <= mem[rd_ptr];
  end

  // 8. Update read and write pointers
  // Pointers naturally wrap around because they are ADDR_WIDTH bits
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wr_ptr <= '0;
      rd_ptr <= '0;
    end
    else begin
      if (write_accept)
        wr_ptr <= wr_ptr + 1'b1;

      if (read_accept)
        rd_ptr <= rd_ptr + 1'b1;
    end
  end

  // 9. Update FIFO occupancy counter and read-valid signal
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      count    <= '0;
      rd_valid <= 1'b0;
    end
    else begin
      rd_valid <= read_accept;

      case ({write_accept, read_accept})
        2'b10:   count <= count + 1'b1;
        2'b01:   count <= count - 1'b1;
        default: count <= count;
      endcase
    end
  end

endmodule
