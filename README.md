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

### Phase 1: Digital Design Foundations

**Stage A – Combinational Building Blocks** ✅  
Basic gates, adders, multiplexers, decoders.

**Stage B – Sequential Building Blocks** ✅ (mostly complete)  
Flip-flops, registers, shift registers, counters, simple register files / small memories.

**Stage C – Control Logic & Simple FSMs** 🔄  
- [x] Sequence Detector FSM – tracks bit patterns across clock cycles to trigger control events  
- [x] Mealy vs. Moore State Machines – separates purely state-dependent outputs from input-dependent outputs  
- [ ] Ready/Valid Handshaking Controller – industry-standard two-wire flow-control protocol (`tvalid`/`tready`) ensuring data transfers only when both sender and receiver are ready

**Stage D – Control Logic & Interface Protocols** (next major milestone)  
After completing Ready/Valid, I will move the flow to Verilator and continue expanding interface and control constructs.

---

### Phase 2: Arithmetic Building Blocks & Edge AI Datapaths
*Goal: Build the core quantized math engines and memory buffers that execute neural-network layers.*

**Stage A – Q-Format Fixed-Point Representation & Saturation Arithmetic**  
Signed integer adders and multipliers using fractional scaling (e.g., Q4.4 or INT8) with clamping/saturation logic so overflows clip cleanly instead of wrapping.

**Stage B – Pipelined Multipliers & the Multiply-Accumulate (MAC) Unit**  
The fundamental compute unit of AI accelerators (`y = y + w · x`), broken into pipeline stages so high-speed multiplications meet timing.

**Stage C – On-Chip FIFOs & Block RAM (BRAM) Memory Inference**  
Synchronous First-In-First-Out circular buffers and coding styles that synthesize into dedicated FPGA SRAM blocks for streaming weights and activations.

**Stage D – ReLU Activation Blocks & Layer Control FSMs**  
Hardware rectification units (`max(0, x)`) and master control state machines that orchestrate weight fetch, MAC cycles, and writing layer results.

---

## How to Run
1. Open any design + testbench pair on [EDA Playground](https://www.edaplayground.com).
2. Select **Icarus Verilog 12.0**.
3. Use compile options: `-Wall -g2012`.
4. Run and inspect console output / EPWave.

(Later stages will include Verilator Makefiles and instructions.)

## Notes
This is a living portfolio. Designs are intentionally kept clean, modular, and well-commented so they can later be composed into larger edge-AI datapaths. Feedback and suggestions are welcome.
