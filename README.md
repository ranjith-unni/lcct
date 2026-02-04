# Laser-Camera Calibration Toolbox (LCCT)

A MATLAB/Octave toolbox for calibrating the geometric transformation between a laser range finder and a camera.

## Overview

The Laser-Camera Calibration Toolbox (LCCT) provides tools and a graphical user interface (GUI) to determine the rotation and translation between a laser scanner and a camera. This is essential for sensor fusion applications, such as colorizing point clouds or projecting 3D data into 2D images.

## Features

- **Robust Calibration**: Uses staged optimization for stable extrinsic parameter estimation.
- **Support for MATLAB & Octave**: Core logic is compatible with both environments.
- **GUI & CLI**: Graphical interface for interactive calibration and CLI for automated workflows.
- **Visual Verification**: Tools to project laser points into images and generate VRML point clouds.

## Project Structure

- `src/`: Core mathematical and utility functions.
- `gui/`: Graphical User Interface files (MATLAB only).
- `examples/`: Sample data and reference calibration results.
- `doc/`: Technical documentation and methodology reports.
- `tests/`: Unit tests for core functions.

## Getting Started

### Prerequisites

- **MATLAB** (R2020a or later recommended) OR **GNU Octave** (6.0 or later).
- [MATLAB Camera Calibration Toolbox](http://www.vision.caltech.edu/bouguetj/calib_doc/) (required for some projections).

### Running the GUI (MATLAB)

Add the `src` and `gui` folders to your path and run:

```matlab
addpath('src', 'gui');
lasercamcalib;
```

### Using the Library (Octave/CLI)

Add the `src` folder to your path and use the core functions directly:

```matlab
addpath('src');
% Example: Estimate transformation between planes
% [R, t] = ...
```

## Documentation

For a detailed explanation of the calibration methodology, see [lcct_techreport.pdf](doc/lcct_techreport.pdf).

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Credits

Original Author: **Ranjith Unnikrishnan**
Carnegie Mellon University, Vision and Mobile Robotics Laboratory
Original Version: 2005
Modernized Version: 2026
