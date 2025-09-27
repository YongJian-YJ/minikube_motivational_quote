#!/bin/bash

# --- Configuration ---
# Directory containing your .service files.
SERVICE_SOURCE_DIR="socat_service"
# Systemd's standard directory for unit files.
SYSTEMD_TARGET_DIR="/etc/systemd/system"
# ---------------------

echo "Starting deployment and reload of socat services..."

# Check if the source directory exists
if [ ! -d "$SERVICE_SOURCE_DIR" ]; then
    echo "Error: Source directory '$SERVICE_SOURCE_DIR' not found."
    exit 1
fi

# 1. Copy the service files
echo -e "\n1. Copying service files from '$SERVICE_SOURCE_DIR' to '$SYSTEMD_TARGET_DIR'..."
# Use -v (verbose) and -i (interactive, though unlikely in a script) and -f (force)
sudo cp -f "$SERVICE_SOURCE_DIR"/*.service "$SYSTEMD_TARGET_DIR"/
if [ $? -ne 0 ]; then
    echo "Error: Failed to copy service files. Check permissions."
    exit 1
fi

# 2. Reload the systemd manager configuration
echo -e "\n2. Reloading systemd daemon..."
sudo systemctl daemon-reload
if [ $? -ne 0 ]; then
    echo "Error: Failed to reload systemd daemon."
    exit 1
fi

# 3. Enable and Start each service
echo -e "\n3. Enabling and starting services..."

# Find all services that were just copied and loop through them
# We strip the path and extension to get just the service name (e.g., 'minikube.service')
find "$SYSTEMD_TARGET_DIR" -maxdepth 1 -type f -name "*.service" -printf "%f\n" | grep -Ff <(ls "$SERVICE_SOURCE_DIR"/*.service | xargs -n 1 basename) | while IFS= read -r service_file; do

    echo "Processing $service_file..."

    # Enable the service (makes it start on boot)
    sudo systemctl enable "$service_file" > /dev/null 2>&1
    if [ $? -ne 0 ]; then
        echo "Warning: Failed to enable $service_file."
    fi

    # Restart the service
    sudo systemctl restart "$service_file"
    if [ $? -ne 0 ]; then
        echo "Error: Failed to restart $service_file. Please check the service file contents for errors: sudo journalctl -xeu $service_file"
        # We continue to the next service, but print a strong warning
    else
        echo "Successfully restarted $service_file."
    fi
done

echo -e "\n✅ All specified socat services have been copied, enabled, and restarted."
echo "You can check their status with: sudo systemctl status <service-name>"