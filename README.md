# Digital Design for Edge AI

Self-directed SystemVerilog portfolio focused on building the digital design foundations required for edge AI hardware — quantized compute engines, memory structures, control logic, and simple accelerators.

## Goals
- Master clean, synthesizable SystemVerilog for combinational and sequential logic
- Write well-structured RTL with accompanying testbenches
- Progressively build the blocks needed for fixed-point arithmetic, MAC units, and edge-inference datapaths

## Tools & Simulation Environment

All SystemVerilog and Verilog designs in this repository were developed and simulated on **EDA Playground**.

- **Simulator**: Icarus Verilog 12.0  
- **Compile options**: `-Wall -g2012`

I plan to migrate to **Verilator** once I reach the later stages of control logic and interface protocols (Stage D and beyond) for faster simulation, better SystemVerilog support, and a more industry-like flow.

## Repository Structure
Digital-Design-for-Edge-AI/

├── SystemVerilog_Progress/

│   ├── Logic_Gates/

│   ├── Combinational-Blocks/

│   ├── Sequential-Logic/

│   └── Control-Logic/

├── Verilog/                  # Early pure-Verilog experiments

└── ENGR270-Digital-Design/   # Course-related work


## Current Progress

### Combinational Logic
- Basic logic gates (AND, OR, NOT, NAND, NOR, XOR, XNOR)
- Half Adder & Full Adder
- 2-to-1 and 4-to-1 Multiplexers
- 4-bit Ripple-Carry Adder
- Hexadecimal to 7-Segment Decoder

### Sequential Logic
- D Flip-Flop with asynchronous reset
- 4-bit Register
- SIPO Shift Register
- Synchronous Up/Down Counter
- Simple 16×4 Register File

### Control Logic (in progress)
- Sequence Detector FSM (1011 pattern)
- Mealy vs. Moore State Machines

---

## Learning Roadmap

### Phase 1: Fundamentals of Digital Logic & Basic SystemVerilog
**Goal:** Master parallel hardware thinking, combinational routing, clocked state storage, and basic control flow.

**Stage A: Basic Logic Gates (Combinational Foundation)** ✅  
- [x] 1. The Inverter (NOT Gate): Single-bit signal inversion (`~`)—the root primitive of CMOS logic.  
- [x] 2. Standard 2-Input Gates (AND, OR, XOR, NAND, NOR): Fundamental Boolean evaluation blocks using continuous assignments (`assign`).

**Stage B: Basic Combinational Building Blocks** ✅  
- [x] 1. The 2-to-1 Multiplexer: Conditional data routing switch (`sel ? in1 : in0`) that directs signals across datapaths.  
- [x] 2. The 4-to-1 Multiplexer: Multi-bit select routing (`always_comb` + `case`) for selecting among multiple weight or activation sources.  
- [x] 3. The 1-bit Half Adder: Root binary addition producing a `Sum` (XOR) and `Carry` (AND) from two input bits.  
- [x] 4. The 1-bit Full Adder: Three-input addition (`A`, `B`, `Carry-In`) enabling multi-bit arithmetic chaining.  
- [x] 5. The 4-bit Ripple-Carry Adder: Hierarchical instantiation chaining four full adders together using vector wires (`logic [3:0]`).  
- [x] 6. Decoder & 7-Segment Display Driver: Truth-table mapping translating 4-bit binary nibbles (`0–F`) into visual display segments for hardware debugging.

**Stage C: Sequential Logic, Memory & Dataflow** ✅  
- [x] 1. D Flip-Flop with Asynchronous Reset: Captures and holds a 1-bit state on a rising clock edge (`always_ff @(posedge clk)`), introducing time to hardware.  
- [x] 2. 4-bit Register (with Enable): Parallel flip-flops controlled by a write-enable (`en`) line to latch multi-bit words without overwriting data every cycle.  
- [x] 3. Shift Register (Serial-In, Parallel-Out): Chains flip-flops to convert sequential bit streams into parallel data words for feeding compute engines.  
- [x] 4. 4-bit Synchronous Up/Down Counter: Combines an incrementer/decrementer with a register to step through memory addresses automatically.  
- [x] 5. Simple Register File / Small RAM Block: Addressable 2D register array (`logic [3:0] mem [15:0]`) with read/write pointers for local weight storage.

**Stage D: Control Logic & Interface Protocols** 🔄  
- [x] 1. Sequence Detector FSM: Finite State Machine that tracks bit patterns across clock cycles to trigger control events.  
- [x] 2. Mealy vs. Moore State Machines: Separates purely state-dependent outputs from input-dependent outputs to prevent combinational glitches.  
- [ ] 3. Ready/Valid Handshaking Controller: The industry-standard two-wire flow-control protocol (`tvalid`/`tready`) ensuring data transfers only when both sender and receiver are ready.

Once Stage D is complete, the development flow will migrate from EDA Playground (Icarus Verilog 12.0) to **Verilator** for faster simulation and a more industry-aligned environment.

---

### Phase 2: Arithmetic Building Blocks & Edge AI Datapaths
**Goal:** Build the core quantized math engines and memory buffers that execute neural network layers.

- [ ] **Stage A: Q-Format Fixed-Point Representation & Saturation Arithmetic**  
  What you build: Signed integer adders and multipliers using fractional scaling (e.g., Q4.4 or INT8) with clamping/saturation logic so overflows clip cleanly instead of wrapping around.

- [ ] **Stage B: Pipelined Multipliers & The Multiply-Accumulate (MAC) Unit**  
  What you build: The fundamental compute unit of AI ($y = y + w \cdot x$), broken up with pipeline registers so high-speed multiplications don't violate clock timing.

- [ ] **Stage C: On-Chip FIFOs & Block RAM (BRAM) Memory Inference**  
  What you build: Synchronous First-In, First-Out circular buffers and coding templates that synthesize directly into dedicated FPGA SRAM blocks to stream weights and activations smoothly.

- [ ] **Stage D: ReLU Activation Blocks & Layer Control FSMs**  
  What you build: Hardware rectification units ($\max(0, x)$) and master control state machines that orchestrate fetching weights, running MAC cycles, and writing out layer results.

---

## How to Run
1. Open any design + testbench pair on [EDA Playground](https://www.edaplayground.com).
2. Select **Icarus Verilog 12.0**.
3. Use compile options: `-Wall -g2012`.
4. Run and inspect console output / EPWave.

(Later stages will include Verilator Makefiles and instructions.)

## Notes
This is a living portfolio. Designs are intentionally kept clean, modular, and well-commented so they can later be composed into larger edge-AI datapaths. Feedback and suggestions are welcome.
