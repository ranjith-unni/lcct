# Laser-Camera Calibration Toolbox (LCCT)

A GNU Octave/MATLAB toolbox for calibrating the geometric transformation between a laser range finder and a camera.

## Overview

The Laser-Camera Calibration Toolbox (LCCT) provides tools and a graphical user interface (GUI) to determine the rotation and translation between a laser scanner and a camera. This is essential for sensor fusion applications, such as colorizing point clouds or projecting 3D data into 2D images.

## Features

- **Robust Calibration**: Uses staged optimization for stable extrinsic parameter estimation.
- **Support for GNU Octave & MATLAB**: Core logic is compatible with both environments.
- **Modern GUI & CLI**: Graphical interface for interactive calibration and CLI for automated workflows.
- **Visual Verification**: Tools to project laser points into images and generate VRML point clouds.

## Project Structure

- `src/`: Core mathematical and utility functions.
- `gui/`: Graphical User Interface files.
- `examples/`: Sample data and reference calibration results.
- `doc/`: Technical documentation and methodology reports.
- `tests/`: Unit tests for core functions.

## Getting Started

### Prerequisites

- **GNU Octave** (6.0 or later) OR **MATLAB** (R2020a or later recommended).
- **Camera Calibration Toolbox**:
  - For **Octave**: [camera_calibration_toolbox_octave](https://github.com/nghiaho12/camera_calibration_toolbox_octave) (Required).
  - For **MATLAB**: [Original Camera Calibration Toolbox](https://robots.stanford.edu/cs223b04/JeanYvesCalib/) (Required for some projections).

### Running the GUI

The recommended way to launch the GUI is via the provided shell script, which works with Octave:

```bash
./run_lcct.sh
```

Alternatively, you can run it from within the Octave or MATLAB shell:

```matlab
addpath('gui', 'src');
lcct_gui;
```

### Scripting and CLI Usage

To use the core logic in your own scripts:

```matlab
addpath('src');
% Example: Estimate transformation between planes
% [R, t] = ...
```

### Running Tests
To run the full test suite from the command line:
You can run the unit tests in both MATLAB and Octave to verify the core mathematical functions.

**From within MATLAB/Octave:**
1. Navigate to the `tests/` directory.
2. Execute the test scripts:
   ```matlab
   test_geometry;
   test_stats;
   ```

**From the Project Root (Octave CLI):**
```bash
octave --path src:tests --eval "test_geometry; test_stats"
```

> [!NOTE]
> If you get a "command not found" error (Exit Code 127), ensure that the Octave binary is in your system `PATH`. On macOS with Homebrew, this is typically `/opt/homebrew/bin/octave`.

## Documentation

For a detailed explanation of the calibration methodology, see [lcct_techreport.pdf](doc/lcct_techreport.pdf).

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Credits

Original Author: **Ranjith Unnikrishnan**
Carnegie Mellon University, Vision and Mobile Robotics Laboratory
Original Version: 2005
Modernized Version: 2026
