# Real-Time FPGA VGA display 
**Engineers**: Nahom Solomon & Christopher Ruiz-Guerra\
**Hardware**: Xilinx Artix-7 (Basys 3)\
**Language**: Verilog HDL

## Project Overview
This project implenets a fully functional **VGA display** on a **Basys 3 FPGA**. The system is programmed to take in programed digital-to-analog conversion in a organized **640x480 display @ 60Hz**

The design is focuses on precise timing calculation for the FPGA's digital timing logic (front porch, back porch, pulse width, display time & sync pulse) to produce a video visual of 12-bit color.

## Technical Features
* **Real-Time VGA Visualization**: Engineered a 25MHz pixel clock and synchronization logic (hsync/vsync) to map 12-bit digital values to assigned X-range and Y-range.

## Repository structure
* `/src`: Primary Verilog design file, paired **respectively with their Simulation testbench** used for timing verification in Vivado.
* `/docs`: Full **technical documentation** including the `FPGA_VGA_Monitor_Controller_Design_Report.pdf`.
* * `/images`: Contains images from the project!.


## How to Deploy
1. **Hardware**:Assign the Basys 3 PMOD headers as defined in the comments of the program.
2. **Synthesis**: Open the project in Xilinx Vivado and add the source file from `/src`
3. **Implementation**: Generate the bitstream and program onto the **Artix-7 FPGA**.
4. **Documentation**: Reference `FPGA_VGA_Monitor_Controller_Design_Report.pdf` for detailed hardware analysis and figures :)


## Images
<p align="center">
<img src="./images/20241105_180742.jpg" width="48%" alt="Oscilloscope waveform of 31.25kHz frequency for HSYNC"> <img src="./images/20241105_180642.jpg" width="48%" alt="Oscilloscope waveform of 59.98Hz frequency for VSYNC">
</p> <img src="./images/20241105_172751.jpg" alt="Oscilloscope waveform of 31.25kHz frequency for HSYNC">
