#!/bin/bash

# CPU Cooler Uninstallation Script
# This script removes all configurations, services, and containers installed by install.sh

set -e  # Exit on any error

echo "=== CPU Cooler Uninstallation Script ==="
echo

# Check if running as root
if [[ $EUID -eq 0 ]]; then
    echo "❌ This script should NOT be run as root. Please run as a regular user."
    exit 1
fi

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "📁 Project directory: $SCRIPT_DIR"
echo

# Check and stop Docker container if docker-compose exists
if [[ -f "$SCRIPT_DIR/docker-compose.yml" ]]; then
    echo "🐳 Found Docker installation. Stopping and removing containers..."
    cd "$SCRIPT_DIR"
    if command -v docker &> /dev/null; then
        docker compose down || true
        rm -f "$SCRIPT_DIR/docker-compose.yml"
        echo "✅ Docker container stopped and compose file removed"
    else
        echo "⚠️  Docker command not found, but docker-compose.yml exists."
    fi
fi

# Stop and disable systemd service (Native method)
echo "🛑 Stopping and disabling systemd service..."
if systemctl --user is-enabled cpu-cooler.service &>/dev/null || systemctl --user is-active cpu-cooler.service &>/dev/null; then
    systemctl --user stop cpu-cooler.service 2>/dev/null || true
    systemctl --user disable cpu-cooler.service 2>/dev/null || true
    echo "✅ Service stopped and disabled"
else
    echo "ℹ️  Systemd service was not active"
fi

# Remove systemd service file
if [[ -f ~/.config/systemd/user/cpu-cooler.service ]]; then
    rm -f ~/.config/systemd/user/cpu-cooler.service
    systemctl --user daemon-reload
    echo "✅ systemd service file removed"
fi

# Remove udev rule (requires sudo)
echo "🔐 Removing udev rule (requires sudo)..."
if [[ -f /etc/udev/rules.d/99-cpu-cooler.rules ]]; then
    sudo rm -f /etc/udev/rules.d/99-cpu-cooler.rules
    sudo udevadm control --reload-rules
    sudo udevadm trigger
    echo "✅ udev rule removed"
else
    echo "ℹ️  udev rule not found"
fi

# Ask about removing Python virtual environment
echo
echo "🐍 Python virtual environment removal:"
if [[ -d "$SCRIPT_DIR/.venv" ]]; then
    echo "   Found virtual environment at: $SCRIPT_DIR/.venv"
    read -p "   Remove Python virtual environment? (Y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]] || [[ -z $REPLY ]]; then
        rm -rf "$SCRIPT_DIR/.venv"
        echo "✅ Python virtual environment removed"
    else
        echo "ℹ️  Python virtual environment kept"
    fi
fi

# Check for any remaining processes
echo
echo "🔍 Checking for running processes..."
if pgrep -f "cpu_cooler.py" >/dev/null; then
    echo "⚠️  Found running cpu_cooler.py processes. Terminating..."
    pkill -f "cpu_cooler.py" || true
    echo "✅ Processes terminated"
else
    echo "ℹ️  No running native processes found"
fi

# Ask about removing project directory
echo
echo "📁 Project directory removal:"
echo "   Current project directory: $SCRIPT_DIR"
read -p "   Remove entire project directory? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "⚠️  This will remove the entire project directory and all files!"
    read -p "   Are you sure? Type 'DELETE' to confirm: " CONFIRM
    if [[ "$CONFIRM" == "DELETE" ]]; then
        cd ..
        rm -rf "$SCRIPT_DIR"
        echo "✅ Project directory removed completely"
        echo
        echo "🎉 Uninstallation completed successfully!"
        exit 0
    else
        echo "ℹ️  Project directory removal cancelled"
    fi
fi

echo
echo "🎉 Uninstallation completed successfully!"
echo "💡 To completely remove the project, run this script again and choose to delete the project directory when prompted."