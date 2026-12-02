# Real-Time FPGA VGA Display 
**Engineers**: Nahom Solomon & Christopher Ruiz-Guerra\
**Hardware**: Xilinx Artix-7 (Basys 3)\
**Language**: Verilog HDL

## Project Overview
This project implements a fully functional **VGA display** on a **Basys 3 FPGA**. The system is programmed to take in programmed digital-to-analog conversion in a organized **640x480 display @ 60Hz** 

The design uses custom **clock-division counters** and precise synchronization logic (front porch, back porch, pulse width, and active display intervals) to render dynamic, switch-selectable national flags in real time.

***This controller is built around a custom clock-division pipeline that steps down the Basys 3's 100 MHz oscillator to a 25 MHz pixel clock (`pclk`). Using this clock, the module tracks horizontal and vertical scanlines to generate standard 640×480 @ 60Hz VGA signals while dynamically rendering switch-selectable national flags in real time.***

## Technical Features
* **Real-Time VGA Visualization**: Engineered a 25MHz pixel clock and synchronization logic (hsync/vsync) to map 12-bit digital values to assigned X-range and Y-range.
* **Dynamic Flag Switching**: Concatenates two onboard switch inputs (*{A, B}*) to switch between three rendered national flags without re-synthesizing.
* **Hardware-Optimized Circle Rendering:** Renders the Japanese flag's center circle (`R = 100`) using signed coordinate offsets (`dx`, `dy`) and squared-distance comparisons (`dx`<sup>2</sup> + `dy`<sup>2</sup> ≥ `R`<sup>2</sup>), eliminating the need for resource-heavy square-root operations in Verilog.

### Display Modes

| Input `{A, B}` | Displayed Flag | Rendering Logic |
| :--- | :--- | :--- |
| `2'b01` | **Japanese Flag** | Real-time circle check (`dx`<sup>2</sup> + `dy`<sup>2</sup> ≥ `R`<sup>2</sup>) centered at `(462, 272)` with `R = 100` |
| `2'b10` | **French Flag** | Vertical tricolor boundaries across horizontal counter `ctrH` |
| `2'b00` / `2'b11` | **Russian Flag** | Horizontal tricolor boundaries across vertical counter `ctrV` |


### VGA Timing Specifications
| Signal | Frequency | Total Period / Counts | Active Display Range | Sync Pulse (Active Low) |
| :--- | :--- | :--- | :--- | :--- |
| **Pixel Clock (`pclk`)** | 25 MHz | 4 ticks (`0–3` of 100 MHz `clk`) | — | 50% duty cycle |
| **Horizontal (`hsync`)** | 31.25 kHz | 800 pixels (`0–799`) | `144` to `784` | 96 pixels |
| **Vertical (`vsync`)** | 59.98 Hz | 521 lines (`0–520`) | `31` to `511` | 2 lines |


### Pinout & Hardware Mapping
The synchronization and debug clock signals are routed through the Basys 3 PMOD JA header, while the 12-bit color channels connect to the onboard VGA resistor DACs.
| Signal | Direction | Basys 3 Pin | Notes |
| :--- | :--- | :--- | :--- |
| `clk` | Input | `W5` | 100 MHz onboard clock |
| `rst` | Input | `L2` | Active-low reset |
| `pclk` | Output | `J1` | PMOD JA (25 MHz debug output) |
| `hsync` | Output | `H1` | PMOD JA |
| `vsync` | Output | `K2` | PMOD JA |
#

## Repository Structure
* `/src`: Primary Verilog design file, paired **respectively with their Simulation testbench** used for timing verification in Vivado.
* `/docs`: Full **technical documentation** including the `FPGA_VGA_Monitor_Controller_Design_Report.pdf`.
* `/images`: Contains images from the project!


## How to Deploy
1. **Hardware**: Assign the Basys 3 PMOD headers as defined in the comments of the program.
2. **Synthesis**: Open the project in Xilinx Vivado and add the source file from `/src`
3. **Implementation**: Generate the bitstream and program onto the **Artix-7 FPGA**.
4. **Documentation**: Reference `FPGA_VGA_Monitor_Controller_Design_Report.pdf` for detailed hardware analysis and figures :)

## Images
<p align="center">
<img src="./images/20241105_180742.jpg" width="48%" alt="Oscilloscope waveform of 31.25kHz frequency for HSYNC"> <img src="./images/20241105_180642.jpg" width="48%" alt="Oscilloscope waveform of 59.98Hz frequency for VSYNC">
</p> <img src="./images/20241105_172751.jpg" alt="Oscilloscope waveform of 31.25kHz frequency for HSYNC">
