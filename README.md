# sobel_filter_verilog
# Sobel Filter 3×3 Pipeline – Verilog HDL with Python Co-simulation

## Project Overview

This repository implements a **Sobel edge detection filter** focused on **vertical edges only** (using the Gy kernel) for a 64×64 grayscale image.

The project demonstrates a fully pipelined hardware architecture in Verilog, including line buffers, a 3×3 sliding window with zero-padding on borders, and computation of the absolute vertical gradient |Gy|.

A Python script handles co-simulation: it loads and resizes the input image, computes an OpenCV reference, sends pixel data to the Verilog simulation, retrieves the HDL result, and displays a detailed comparison.

## Key Features

- Pure Verilog implementation (no synthesis required)
- Co-simulation via file-based communication (`pixels.txt` + `$display`)
- No C++ or Verilator needed – works with Icarus Verilog on Windows
- Detailed result visualization using Matplotlib (original image, OpenCV reference, Verilog HDL output, difference map, histogram)
- Similarity metric displayed (percentage of pixels with difference ≤ 40)

