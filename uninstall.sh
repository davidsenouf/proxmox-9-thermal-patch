#!/usr/bin/env bash

echo "--- Proxmox Thermal UI Uninstaller ---"

API_FILE="/usr/share/perl5/PVE/API2/Nodes.pm"
GUI_FILE="/usr/share/pve-manager/js/pvemanagerlib.js"

echo "-> Restoring original API file..."
if [ -f "${API_FILE}.bak" ]; then
    mv "${API_FILE}.bak" "$API_FILE"
else
    echo "   No backup found for Nodes.pm!"
fi

echo "-> Restoring original GUI file..."
if [ -f "${GUI_FILE}.bak" ]; then
    mv "${GUI_FILE}.bak" "$GUI_FILE"
else
    echo "   No backup found for pvemanagerlib.js!"
fi

echo "-> Restarting pveproxy service..."
systemctl restart pveproxy

echo "--- Uninstallation Complete! ---"
echo "Please hard-refresh your browser (Ctrl + F5 or Cmd + Shift + R)."
