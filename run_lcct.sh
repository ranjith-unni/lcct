#!/bin/bash
# Launch the functionality of the Laser-Camera Calibration Toolbox (LCCT)
# This script keeps the Octave process alive until the GUI window is closed.

octave --no-gui --path gui:src --eval "lcct_gui; waitfor(gcf)"
