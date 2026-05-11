#!/bin/sh

# Apply udev rules for the USB device
udevadm control --reload-rules && udevadm trigger

# Run the main application
python /app/cpu_cooler.py