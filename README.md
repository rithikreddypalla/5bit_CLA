# 5-bit Carry Lookahead Adder

![Process](https://img.shields.io/badge/process-TSMC%20180nm-blue)
![Layout](https://img.shields.io/badge/layout-Magic%20VLSI-purple)
![Simulation](https://img.shields.io/badge/simulation-Ngspice-red)
![HDL](https://img.shields.io/badge/HDL-Verilog-green)
![FPGA](https://img.shields.io/badge/FPGA-Spartan--7-orange)

A registered 5-bit carry lookahead adder (CLA) designed at transistor level in TSMC 180 nm CMOS, taken from schematic through layout to hardware. The carry logic is built from NAND gates only, the input and output registers are TSPC flip-flops, and the design reaches a post-layout clock of about **1.36 GHz**. The same logic was also described in Verilog and tested on a Spartan-7 FPGA.

## Highlights

| | |
|---|---|
| Technology | TSMC 180 nm, VDD = 1.8 V, λ = 0.09 µm |
| Structure | 10 input flip-flops, 5-bit CLA, 6 output flip-flops (5 sum bits and carry out) |
| Logic style | Carry generator uses only 2 to 5 input NAND gates and inverters |
| Flip-flop | True single-phase clock (TSPC) |
| Worst-case sum delay | 664 ps pre-layout, **564 ps** post-layout |
| Best clock | 1.15 GHz pre-layout, **1.36 GHz** post-layout |
| Verification | Ngspice pre and post-layout, Verilog simulation, Spartan-7 hardware |

## Architecture

```mermaid
flowchart LR
    A["a[4:0]"] --> DA["Input<br/>D flip-flops"]
    B["b[4:0]"] --> DB["Input<br/>D flip-flops"]
    DA --> PG["Propagate / Generate<br/>P = A xor B<br/>G = A and B"]
    DB --> PG
    PG -->|"P, G"| CG["Carry generator<br/>NAND-only<br/>C1 to C4, Cout"]
    PG -->|P| SUM["Sum generator<br/>S = P xor C"]
    CG -->|carries| SUM
    SUM --> DS["Output<br/>D flip-flops"]
    CG -->|Cout| DS
    DS --> S["s[4:0]"]
    DS --> C["cout"]
    CLK(["clk"]) -.-> DA
    CLK -.-> DB
    CLK -.-> DS
```

Inputs are captured on a rising clock edge and the sum appears at the next rising edge. With carry-in tied to 0, the carries are computed in parallel from the propagate and generate signals:

```
C1   = G0
C2   = G1 + P1·G0
C3   = G2 + P2·G1 + P2·P1·G0
C4   = G3 + P3·G2 + P3·P2·G1 + P3·P2·P1·G0
Cout = G4 + P4·G3 + P4·P3·G2 + P4·P3·P2·G1 + P4·P3·P2·P1·G0
S_i  = P_i xor C_(i-1)
```

Each OR of products is built as a NAND of NANDs using De Morgan's theorem, so the whole carry block needs only NAND gates and inverters.

| Carry block | Propagate / generate block | Sum block |
|---|---|---|
| <img src="docs/sketches/carry_block.jpeg" height="260"> | <img src="docs/sketches/propagate_generate_block.jpeg" height="160"> | <img src="docs/sketches/sum_block.jpeg" height="160"> |

## Design decisions

- **Flip-flop: TSPC.** Transmission-gate and dual-latch flip-flops were considered. TSPC needs only one clock phase, has small setup and hold times and uses less area.
- **Adder: simplified CMOS carry logic.** A direct CMOS carry generator is large and slow. A Manchester carry chain is fast but hard to integrate with the registers. A simplified NAND-only structure is easier to lay out and is 100 to 150 ps faster than the direct version.
- **XOR: four 2-input NANDs.** XOR is the most expensive gate in area. Four-NAND, GDI and three-transistor versions were compared, and the four-NAND version had the lowest delay at 1.8 V, although it uses the most area.
- **Sizing.** Minimum inverter is 20λ NMOS and 40λ PMOS, and every other gate is sized from it. NAND gates keep a 40λ PMOS and scale the NMOS stack with the number of inputs.

| Gate | NMOS width | PMOS width |
|---|---|---|
| Inverter | 20λ | 40λ |
| NAND2 | 40λ | 40λ |
| NAND3 | 60λ | 40λ |
| NAND4 | 80λ | 40λ |
| NAND5 | 100λ | 40λ |

| XOR from four NAND gates | Positive-edge TSPC flip-flop |
|---|---|
| <img src="docs/reference_figures/nand_based_xor.png" height="150"> | <img src="docs/reference_figures/tspc_flip_flop.png" height="260"> |

The two figures above are reference illustrations of the published XOR and TSPC structures cited below, not original drawings. The full CLA schematic and the NAND equivalence page in [docs/reference_figures](docs/reference_figures) are likewise third-party background material, credited to their original authors and sources.

## Pre-layout simulation (Ngspice)

D-flip-flop timing:

| Parameter | Value |
|---|---|
| Clock to Q, rise | 64.77 ps |
| Clock to Q, fall | 136.40 ps |
| Setup, rise | 67.77 ps |
| Setup, fall | 59.45 ps |
| Hold, fall | 14.52 ps |

Adder propagation delays:

| Path | Max rise | Max fall | Min rise | Min fall |
|---|---|---|---|---|
| Carry | 601.00 ps | 603.81 ps | 164.50 ps | 154.52 ps |
| Sum | 664.10 ps | 661.27 ps | 239.18 ps | 230.60 ps |

Maximum clock rate from the setup equation $T_{pcq,max} + T_{comb,max} + T_{setup,max} \le T_{clk}$:

$$136.40 + 664.10 + 67.77 = 868.27\ \text{ps} \;\Rightarrow\; f_{max} = 1.151\ \text{GHz}$$

The hold condition $T_{pcq,min} + T_{comb,min} \ge T_{hold,max}$ holds with $64.77 + 154.52 \ge 14.52$ ps.

| Adder behaviour | Registered adder at 900 ps clock |
|---|---|
| ![Adder behaviour](Ngspice/Pre-layout/Plots/Adder/Adder_behaviour.png) | ![Final circuit](Ngspice/Pre-layout/Plots/Final_Circuit/Final_circuit_behaviour.png) |

## Layout (Magic)

Gates were laid out with Euler paths so that diffusion is shared between neighbouring transistors, which reduces parasitic capacitance. As a result some post-layout delays are lower than the pre-layout ones.

| Inverter | NAND2 | NAND3 | NAND4 | NAND5 |
|---|---|---|---|---|
| <img src="Magic/Images/Inverter.png" height="220"> | <img src="Magic/Images/2iNAND.png" height="220"> | <img src="Magic/Images/3iNAND.png" height="220"> | <img src="Magic/Images/4iNAND.png" height="220"> | <img src="Magic/Images/5iNAND.png" height="220"> |

| XOR (four NAND) | D flip-flop (TSPC) |
|---|---|
| ![XOR layout](Magic/Images/XOR.png) | ![D flip-flop layout](Magic/Images/D-Flipflop.png) |

The adder is laid out left to right as the propagate and generate block, the carry generator and the sum generator. Minimum wire pitch is 3λ.

![Adder layout](Magic/Images/Adder.png)

The full circuit places the input flip-flops on the left and the output flip-flops on the right of the adder.

![Complete layout](Magic/Images/Final_Circuit_Magic.png)

Stick diagrams for the gates are in [Magic/Stick_Diagrams](Magic/Stick_Diagrams), and a hand-drawn floorplan is in [docs/sketches](docs/sketches/floorplan_sketch.jpeg).

## Post-layout simulation

The extracted netlists were simulated with the same testbenches.

Adder propagation delays:

| Path | Max rise | Max fall | Min rise | Min fall |
|---|---|---|---|---|
| Carry | 423.45 ps | 423.69 ps | 178.99 ps | 139.03 ps |
| Sum | 536.16 ps | 564.42 ps | 99.33 ps | 98.38 ps |

Setup equation with the post-layout values:

$$116.06 + 564.42 + 52.87 = 733.35\ \text{ps} \;\Rightarrow\; f_{max} = 1.363\ \text{GHz}$$

The hold time is 22.92 ps and the hold condition is satisfied.

| Adder behaviour | Registered adder, 800 ps clock |
|---|---|
| ![Adder behaviour post-layout](Ngspice/Post-layout/Plots/Adder/Adder_behaviour_post-layout.png) | ![Final circuit post-layout](Ngspice/Post-layout/Plots/Final_Circuit/Final_circuit_behaviour.png) |

The complete-circuit test adds `10001 + 10011` and gets `00100` with carry out 1, available one clock edge after the inputs.

### Pre-layout versus post-layout

| Parameter | Pre-layout | Post-layout |
|---|---|---|
| Worst-case delay | 664.10 ps | 564.42 ps |
| Maximum clock | 1.151 GHz | 1.363 GHz |

## Verilog

[Verilog/CLA_Adder.v](Verilog/CLA_Adder.v) builds the adder from the same NAND-only gate modules, with registers at the inputs and outputs. [Verilog/CLA_Adder_testbench.v](Verilog/CLA_Adder_testbench.v) applies a set of input pairs and dumps a waveform in which each sum appears on the next rising clock edge.

![Testbench waveform](Verilog/testbench_waveform.png)

## FPGA implementation

The Verilog design was mapped to a Spartan-7 Boolean board using Xilinx Vivado with a constraints file that maps the 10 input flip-flops and 6 output flip-flops to board pins. Outputs were observed on an oscilloscope.

| Board | Synthesized schematic |
|---|---|
| <img src="FPGA/board.jpeg" height="300"> | <img src="FPGA/vivado_schematic.jpeg" height="300"> |

| Oscilloscope capture 1 | Oscilloscope capture 2 | Oscilloscope capture 3 |
|---|---|---|
| <img src="FPGA/oscilloscope_1.jpeg" height="230"> | <img src="FPGA/oscilloscope_2.jpeg" height="230"> | <img src="FPGA/oscilloscope_3.jpeg" height="230"> |

## Running the simulations

**Verilog** (Icarus Verilog and GTKWave)

```bash
cd Verilog
iverilog -o sim CLA_Adder.v CLA_Adder_testbench.v
vvp sim
gtkwave cla5_dff.vcd
```

**Ngspice.** The netlists include `TSMC_180nm.txt` by relative path, so run them from the `Ngspice` folder.

```bash
cd Ngspice
ngspice Pre-layout/Codes/Final_Circuit/final.cir
ngspice Post-layout/Codes/Final_Circuit/final.cir
ngspice Pre-layout/Codes/Adder/Adder_carry_delay_max.cir   # prints the measured delays
```

**Magic layout**

```bash
cd Magic/Layout
magic -T SCN6M_DEEP.09 final.mag
```

## Repository layout

```
.
├── Verilog/          Verilog design and testbench
├── Ngspice/
│   ├── TSMC_180nm.txt    Transistor models
│   ├── Pre-layout/       Netlists (Codes) and results (Plots)
│   └── Post-layout/      Extracted netlists and results
├── Magic/
│   ├── Layout/           .mag layouts, extracted SPICE and tech file
│   ├── Images/           Layout screenshots
│   └── Stick_Diagrams/
├── FPGA/             Board photos, oscilloscope captures, Vivado schematic
└── docs/
    ├── sketches/            Hand-drawn design sketches
    └── reference_figures/   Third-party background figures
```

## Trade-offs and future work

**Advantages:** parallel carry computation, scalable structure, and a NAND-only carry block that keeps the layout regular.

**Limitations:** more transistors than a ripple-carry adder, higher switching power because of the parallel logic, and more complex routing as the width grows.

**Next steps:**
- Try more area-efficient XOR implementations.
- Explore a Manchester carry chain for further speed and area gains.
- Optimise the layout further to reduce parasitics.
- Add a carry-in input.

## References

1. N. H. E. Weste and D. M. Harris, *CMOS VLSI Design: A Circuits and Systems Perspective*, 4th ed.
2. J. M. Rabaey, A. P. Chandrakasan and B. Nikolic, *Digital Integrated Circuits: A Design Perspective*, 2nd ed.
3. N. Ahmad and R. Hasan, "Design of XOR gates in VLSI implementation," Massey University.
4. J. Shaikh and H. Rahaman, "High speed and low power presettable modified TSPC D flip-flop design," IIEST Shibpur.
