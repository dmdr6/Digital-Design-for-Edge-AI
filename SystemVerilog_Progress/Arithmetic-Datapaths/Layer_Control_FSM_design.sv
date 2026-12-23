`timescale 1ns/1ps

module layer_controller #(
  parameter NUM_ITEMS = 4,
  parameter COUNT_WIDTH = (NUM_ITEMS <= 1) ? 1 : $clog2(NUM_ITEMS)
)(
  input  logic clk,
  input  logic rst_n,

  input  logic start,
  input  logic weight_valid,
  input  logic mac_done,

  output logic weight_req,
  output logic mac_start,
  output logic result_write,

  output logic busy,
  output logic done,

  output logic [COUNT_WIDTH-1:0] weight_index
);
  
  // 1. Declare FSM states
  typedef enum logic [2:0] {
    IDLE,
    FETCH,
    MAC_START,
    MAC_WAIT,
    WRITE,
    DONE
  } state_t;
  
  state_t state, next_state;
  
  // 2. State register
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      state <= IDLE;
    else
      state <= next_state;
  end
  
  // 3. Next-state logic
  always_comb begin
    next_state = state;
    
    case (state)
      
      IDLE: begin
        if (start)
          next_state = FETCH;
      end
      
      FETCH: begin
        if (weight_valid)
          next_state = MAC_START;
      end

      MAC_START: begin
        next_state = MAC_WAIT;
      end
      
      MAC_WAIT: begin
        if (mac_done) begin
          if (weight_index == NUM_ITEMS - 1)
            next_state = WRITE;
          else
            next_state = FETCH;
        end
      end
      
      WRITE: begin
        next_state = DONE;
      end
      
      DONE: begin
        next_state = IDLE;
      end

      default: begin
        next_state = IDLE;
      end
    
    endcase
  end
  
  // 4. Weight index counter
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      weight_index <= '0;
    end
    else begin
      if (state == IDLE && start)
        weight_index <= '0;
      else if (state == MAC_WAIT && mac_done && weight_index != NUM_ITEMS - 1)
        weight_index <= weight_index + 1'b1;
    end
  end
  
  // 5. Generate controller output signals
  always_comb begin
    weight_req   = 1'b0;
    mac_start    = 1'b0;
    result_write = 1'b0;
    busy         = 1'b1;
    done         = 1'b0;
    
    case (state)
      
      IDLE: begin
        busy = 1'b0;
      end
      
      FETCH: begin
        weight_req = 1'b1;
      end
      
      MAC_START: begin
        mac_start = 1'b1;
      end
      
      MAC_WAIT: begin
        // Wait for MAC completion
      end
      
      WRITE: begin
        result_write = 1'b1;
      end
      
      DONE: begin
        busy = 1'b0;
        done = 1'b1;
      end
      
      default: begin
        busy = 1'b0;
      end
    
    endcase
  end

endmodule
