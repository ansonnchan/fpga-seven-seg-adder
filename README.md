# fpga-seven-seg-adder

A 4-bit adding calculator in SystemVerilog. Two registers hold numbers entered on the switches, and the numbers and their sum appear on the 7-segment displays of a Terasic DE10-Lite FPGA. The hex decoder is checked with a self-checking testbench.

This is my work for **Lab 4 of CPEN 211 (UBC, 2025W)**. The lab handout isn't included in this repo.

> **Academic integrity:** This repo is a personal portfolio of my own coursework. It's here to show what I built and learned, not as a solution for others. If you're taking CPEN 211, please don't copy this code into your submission. Course materials belong to their authors, so please don't redistribute them.
>
> This repository may be taken down or made private at any time at the request of the UBC Department of Electrical and Computer Engineering (ECE) or the CPEN 211 teaching team.

## Demo

Loading A and B with SW9/SW8 and SW3–SW0, clocking with KEY1, and reading A + B on HEX1–HEX0:

[▶ Watch the demo (`assets/fpga-seven-seg-demo.mp4`)](assets/fpga-seven-seg-demo.mp4)

### Simulation

The self-checking testbench ([`src/sevenseg_tb.sv`](src/sevenseg_tb.sv)) applies all 16 hex digits from [`src/sevenseg.tv`](src/sevenseg.tv). It applies one vector per clock cycle and compares `segments` to the expected value on each falling edge. In Questa, every vector passes:

![Questa transcript: 16 tests completed with 0 errors](assets/questa-transcript.png)

The waveform shows `data` counting from 0 to F, with `segments` matching `segments_expected` the whole way:

![Questa waveform of the 16-vector run](assets/questa-waveforms.png)

## What it does

### 7-segment decoder

[`src/sevenseg.sv`](src/sevenseg.sv) turns a 4-bit hex digit into the seven segment signals `{g, f, e, d, c, b, a}`. The DE10-Lite displays are active low, so a `0` turns a segment on. B, C and D are drawn lowercase (b, c, d) so they can't be confused with 8, 0 and 0.

| Digit | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | A | b | c | d | E | F |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `segments` (hex) | 40 | 79 | 24 | 30 | 19 | 12 | 02 | 78 | 00 | 18 | 08 | 03 | 27 | 21 | 06 | 0E |

The full truth table is in [`docs/seven-seg-truth-table.pdf`](docs/seven-seg-truth-table.pdf).

### Calculator

[`src/calc_top.sv`](src/calc_top.sv) has two 4-bit registers, A and B (4 D flip-flops each). Both load from `SW[3:0]` on the rising edge of the `KEY[1]` clock when their enable switch is on. Their sum is 5 bits wide so the carry is kept (the largest sum is F + F = 1E).

| Display | Shows |
|---|---|
| HEX5 | Register A |
| HEX4 | off |
| HEX3 | Register B |
| HEX2 | off |
| HEX1, HEX0 | A + B (`00`–`1E`) |
| LEDR9–LEDR0 | The switch values |

**Using it:**
1. **Clear:** hold `KEY[0]` (reset), then press and release `KEY[1]` (clock). The registers update when the button is released.
2. **Load A:** turn on SW9, set the value on SW3–SW0, then press and release `KEY[1]`.
3. **Load B:** do the same with SW8. Turning on both SW9 and SW8 loads the same value into both registers.

The sum on HEX1–HEX0 updates as soon as either register changes.

## Hardware setup

- **Board:** Terasic DE10-Lite
- **FPGA:** Intel MAX 10, `10M50DAF484C7G` (484-pin FBGA, speed grade 7)
- **Programming:** onboard USB-Blaster over a USB type-B cable

Switches, LEDs and displays use 3.3-V LVTTL; the push buttons are 3.3-V Schmitt trigger inputs:

| Signal | Board | FPGA pin |
|---|---|---|
| Register A enable | SW9 | F15 |
| Register B enable | SW8 | B14 |
| Input value `SW[3:0]` | SW3, SW2, SW1, SW0 | C12, D12, C11, C10 |
| Clock | KEY1 | A7 |
| Reset (active low) | KEY0 | B8 |
| `LEDR[9:0]` | LEDR9–LEDR0 | B11, A11, D14, E14, C13, D13, B10, A10, A9, A8 |
| `HEX5`–`HEX0` | 7-segment displays | Terasic standard assignments in `calc_top.qsf` |

## Toolchain

- **Quartus Prime Lite 24.1**: synthesis, pin assignment and programming the board
- **Questa (Intel FPGA Starter Edition)**: simulation

### Simulate (Questa)

1. Create a Questa project in `src/` and add `sevenseg.sv` and `sevenseg_tb.sv`. Keep `sevenseg.tv` in the same folder.
2. Compile All, then start simulating `testbench` with full visibility turned on.
3. Run `run -all` in the Transcript pane. It should print `16 tests completed with 0 errors` at 175 ns.

### Build and program (Quartus)

1. Open `calc_top.qpf` from the repo root. The device, top-level entity, source files and pin assignments are already set in `calc_top.qsf`.
2. Start Compilation.
3. Open **Tools → Programmer**, choose **USB-Blaster** under Hardware Setup, and load `output_files/calc_top.sof`.
4. Clear the registers, then load A and B as described in [Using it](#calculator).
