# Laser-Camera Calibration Toolbox (LCCT)

A modernized GNU Octave/MATLAB toolbox for calibrating the geometric transformation between a laser range finder and a camera.

## Overview

The Laser-Camera Calibration Toolbox (LCCT) provides a streamlined graphical user interface (GUI) to determine the rotation and translation between a laser scanner and a camera. This is essential for sensor fusion applications, such as colorizing point clouds or projecting 3D data into 2D images.

## Features

- **Robust Calibration**: Uses staged optimization for stable extrinsic parameter estimation.
- **First-Class GNU Octave Support**: Fully compatible with Octave 6.0+ via a dedicated headless launcher.
- **Modernized Programmatic GUI**: A new, responsive interface built without legacy `.fig` dependencies.
- **Improved 3D Viewer**: Integrated WebGL-based VRML/X3D viewer for inspecting results with high-definition point clouds.
- **Dynamic Normalization**: Automatic centering and orientation of point clouds for easier inspection.
- **Extrinsic Loader**: Load previously saved calibration results directly into the visualizer.

## Getting Started

### Prerequisites

- **GNU Octave** (6.0 or later) OR **MATLAB** (R2020a or later recommended).
- **Camera Calibration Toolbox**:
  - For **Octave**: [camera_calibration_toolbox_octave](https://github.com/nghiaho12/camera_calibration_toolbox_octave) (Required).
  - For **MATLAB**: [Original Camera Calibration Toolbox](https://robots.stanford.edu/cs223b04/JeanYvesCalib/)

### Running the GUI

The recommended entry point is the provided shell script:

```bash
./run_lcct.sh
```

Alternatively, launch from within Octave or MATLAB:

```matlab
addpath('gui', 'src');
lcct_gui;
```

---

## User Instructions

The GUI is organized into four main sections:

### 1. Configuration
- **Select Camera Calib File**: Load a `.mat` file containing your camera's intrinsic calibration (focal length, principal point, distortion). This is typically generated using the MCCT (Multi-Camera Calibration Toolbox) or standard Camera Calibration Toolbox.

### 2. Data Management
- **Search / Add Scans**: Select a scan file in your data directory. The toolbox will automatically identify matching range/image pairs based on the filename patterns.
- **Preview Scans**: Quickly cycle through your range images to verify data quality.

### 3. Calibration
- **Select Planes**: The core interaction step. For each scan, use the mouse to define a polygon around a flat calibration target (e.g., a checkerboard background).
    - **Left Click**: Add polygon vertex.
    - **ESC**: Undo last vertex.
    - **ENTER**: Finalize polygon for that scan.
- **Run Calibration**: Executes the two-stage optimization. Requires at least one labeled plane, but 10 or more are recommended for high precision.
- **Save Results**: Export the resulting transformation ($R$ and $t$) to MATLAB scripts (`_calib_1.m`, `_calib_2.m`) and a comment log.

### 4. Visualize Results
- **Select Extrinsic Calibration file**: Load a previously saved `_calib_2.m` file to skip the calibration step and go straight to visualization.
- **Colorize Scan (VRML)**: Project a range scan into its corresponding color image to generate a colorized 3D point cloud (`rgbScan.wrl`).
- **View WRL File**: Open any VRML file in the interactive 3D viewer. The viewer includes automatic normalization to ensure the scan is centered and upright.

---

## Project Structure

- `src/`: Core mathematical and utility functions (TLS, geometry, VRML generation).
- `gui/`: Modernized UI components and 3D viewer logic.
- `examples/`: Sample data and reference calibration results.
- `tests/`: Robust unit tests for core functionality.

## Credits

- **Original Author**: Ranjith Unnikrishnan (Carnegie Mellon University, 2005)
- **Original Project Page**: [https://www.cs.cmu.edu/~ranjith/lcct.html](https://www.cs.cmu.edu/~ranjith/lcct.html)
- **Modernization**: 2026 Refactor for Octave compatibility and enhanced UX.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
