#!/bin/bash

# CPU Cooler Installation Script
# This script automates the setup of the CPU cooler display service
# Supports both Native (Python venv) and Docker installations.

set -e  # Exit on any error

echo "=== CPU Cooler Installation Script ==="
echo

# Check if running as root
if [[ $EUID -eq 0 ]]; then
    echo "❌ This script should NOT be run as root. Please run as a regular user."
    exit 1
fi

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "📁 Installation directory: $SCRIPT_DIR"
echo

# Set permissions for uninstall script
echo "🔧 Setting permissions for uninstall script..."
chmod +x "$SCRIPT_DIR/uninstall.sh"
echo "✅ Uninstall script is now executable"
echo

# Check for USB device
echo "🔍 Checking for CPU cooler USB device..."
if lsusb | grep -q "aa88:8666"; then
    echo "✅ CPU cooler device found (aa88:8666)"
else
    echo "⚠️  CPU cooler device not found. Make sure it's connected."
    read -p "Continue anyway? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi
echo

# Detect CPU type and temperature sensor using Linux hwmon (No Python required)
echo "🌡️  Detecting CPU temperature sensors..."
CPU_SENSOR=""

# Loop through hardware monitors to find known CPU sensors
for hwmon in /sys/class/hwmon/hwmon*/name 2>/dev/null; do
    if [ -f "$hwmon" ]; then
        sensor_name=$(cat "$hwmon" 2>/dev/null)
        if [[ "$sensor_name" == "coretemp" || "$sensor_name" == "k10temp" ]]; then
            CPU_SENSOR="$sensor_name"
            break
        fi
    fi
done

# Fallback if no specific sensor is found
if [ -z "$CPU_SENSOR" ]; then
    CPU_SENSOR="coretemp"
    echo "⚠️  Could not automatically detect CPU sensor. Defaulting to: $CPU_SENSOR"
else
    echo "🎯 Selected sensor: $CPU_SENSOR"
fi
echo

# Install udev rule (requires sudo) - Required for both Docker and Native
echo "🔐 Installing udev rule (requires sudo)..."
if [[ -f "$SCRIPT_DIR/99-cpu-cooler.rules" ]]; then
    sudo cp "$SCRIPT_DIR/99-cpu-cooler.rules" /etc/udev/rules.d/
    sudo udevadm control --reload-rules
    sudo udevadm trigger
    echo "✅ udev rule installed"
else
    echo "❌ 99-cpu-cooler.rules not found in $SCRIPT_DIR"
    exit 1
fi
echo

# Ask user for installation method
echo "⚙️  Choose Installation Method:"
echo "   1) Docker (Recommended - requires Docker and Docker Compose installed)"
echo "   2) Native (Python virtual environment)"
read -p "Select option (1 or 2): " INSTALL_METHOD
echo

if [[ "$INSTALL_METHOD" == "1" ]]; then
    echo "🐳 Starting Docker installation..."
    
    # Verify if Docker is installed
    if ! command -v docker &> /dev/null; then
        echo "❌ Docker is not installed. Please install Docker first or use Native method."
        exit 1
    fi

    # Generate docker-compose.yml dynamically
    echo "📝 Generating docker-compose.yml..."
    cat <<EOF > "$SCRIPT_DIR/docker-compose.yml"
services:
  watercooler-controller:
    image: ghcr.io/rafaelwms/linux-watercooler-display:latest
    container_name: watercooler-display
    privileged: true
    restart: unless-stopped
    network_mode: host
    volumes:
      - /dev/bus/usb:/dev/bus/usb
    environment:
      - CPU_SENSOR=$CPU_SENSOR
EOF
    echo "✅ docker-compose.yml created successfully"

    # Start the container
    echo "🚀 Starting Docker container..."
    cd "$SCRIPT_DIR"
    docker compose up -d
    
    echo
    echo "🎉 Docker Installation completed successfully!"
    echo "   - Container: watercooler-display"
    echo "   - Logs: docker logs -f watercooler-display"

elif [[ "$INSTALL_METHOD" == "2" ]]; then
    echo "🐍 Starting Native Python installation..."
    
    # Check and install python3-venv if needed
    echo "🔍 Checking Python virtual environment support..."
    if ! python3 -c "import ensurepip" &>/dev/null; then
        echo "📦 Installing python3-venv package (requires sudo)..."
        if command -v apt &>/dev/null; then
            sudo apt update && sudo apt install -y python3-venv
        elif command -v dnf &>/dev/null; then
            sudo dnf install -y python3-venv
        elif command -v pacman &>/dev/null; then
            sudo pacman -S --noconfirm python-virtualenv
        else
            echo "❌ Could not detect package manager. Please install python3-venv manually."
            exit 1
        fi
        echo "✅ python3-venv installed"
    fi
    echo

    # Create Python virtual environment
    echo "🐍 Setting up Python virtual environment..."
    if [[ ! -d "$SCRIPT_DIR/.venv" ]]; then
        python3 -m venv "$SCRIPT_DIR/.venv"
        echo "✅ Virtual environment created"
    fi

    # Activate virtual environment and install packages
    echo "📦 Installing Python packages..."
    "$SCRIPT_DIR/.venv/bin/pip" install --upgrade pip
    "$SCRIPT_DIR/.venv/bin/pip" install psutil pyusb
    echo "✅ Python packages installed"
    echo

    # Update cpu_cooler.py with the correct sensor
    echo "🔧 Updating cpu_cooler.py with detected sensor..."
    # Replace the default 'coretemp' fallback or existing sensor with the detected one
    sed -i "s/temps\['[^']*'\]/temps['$CPU_SENSOR']/g" "$SCRIPT_DIR/cpu_cooler.py"
    echo "✅ cpu_cooler.py updated"
    echo

    # Update service file with absolute paths
    echo "🔧 Updating service file paths..."
    SERVICE_FILE="$SCRIPT_DIR/cpu-cooler.service"
    TEMP_SERVICE="/tmp/cpu-cooler.service"
    sed "s|%h/cpu-cooler|$SCRIPT_DIR|g" "$SERVICE_FILE" > "$TEMP_SERVICE"
    
    # Install systemd service
    echo "🚀 Installing systemd service..."
    mkdir -p ~/.config/systemd/user
    cp "$TEMP_SERVICE" ~/.config/systemd/user/cpu-cooler.service
    systemctl --user daemon-reload
    rm -f "$TEMP_SERVICE"
    echo "✅ systemd service installed"
    echo

    # Enable and start service
    echo "🎬 Enabling and starting service..."
    systemctl --user enable cpu-cooler.service
    systemctl --user start cpu-cooler.service

    echo
    echo "🎉 Native Installation completed successfully!"
    echo "   - Service: cpu-cooler.service"
    echo "   - Status: systemctl --user status cpu-cooler.service"
    echo "   - Logs: journalctl --user -u cpu-cooler.service -f"
else
    echo "❌ Invalid option selected. Exiting."
    exit 1
fi

echo
echo "🔄 The service will start automatically on boot."
echo "📱 Your CPU temperature should now be displayed on the cooler."