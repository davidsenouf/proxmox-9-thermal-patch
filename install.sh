#!/usr/bin/env bash

echo "--- Proxmox 9.x Thermal UI Installer ---"

# 1. Define target files
API_FILE="/usr/share/perl5/PVE/API2/Nodes.pm"
GUI_FILE="/usr/share/pve-manager/js/pvemanagerlib.js"

# 2. Create absolute backups (so we can safely uninstall later)
echo "-> Backing up original files..."
cp "$API_FILE" "${API_FILE}.bak"
cp "$GUI_FILE" "${GUI_FILE}.bak"

# 3. Patch the Perl API to fetch sensor JSON
echo "-> Patching API Backend (Nodes.pm)..."
if grep -q "thermalstate" "$API_FILE"; then
    echo "   API already patched. Skipping."
else
    # Injects the sensors command right above the disk info variable
    sed -i "s/my \$dinfo = df('\/', 1);/\$res->{thermalstate} = \`sensors -j\`;\n    my \$dinfo = df('\/', 1);/" "$API_FILE"
fi

# 4. Patch the ExtJS Web GUI
echo "-> Patching Web GUI (pvemanagerlib.js)..."
if grep -q "itemId: 'thermal'" "$GUI_FILE"; then
    echo "   GUI already patched. Skipping."
else
    # Create the JavaScript block to inject
    cat << 'EOF' > /tmp/thermal_widget.js
        {
            itemId: 'thermal',
            colspan: 2,
            printBar: false,
            title: gettext('CPU Temperature'),
            textField: 'thermalstate',
            renderer: function(value) {
                try {
                    let data = JSON.parse(value);
                    let cpuTemp = 'Awaiting Sensor Data...';
                    // Search for common AMD and Intel thermal modules
                    let sensorKey = Object.keys(data).find(k => k.startsWith('coretemp') || k.startsWith('k10temp') || k.startsWith('nct'));
                    if (sensorKey && data[sensorKey]) {
                        // Locate Tdie, Tctl, or Package temperatures
                        let tempObj = data[sensorKey].Tdie || data[sensorKey].Tctl || data[sensorKey]['Package id 0'];
                        if (tempObj) {
                            cpuTemp = Object.values(tempObj)[0].toFixed(1) + ' ℃';
                        }
                    }
                    return cpuTemp;
                } catch (e) {
                    return 'Parsing Error';
                }
            }
        },
EOF

    # Use awk to find the version block and inject the new widget immediately after
    awk '/itemId: '\''version'\''/{flag=1} flag && /},/{print; while((getline line < "/tmp/thermal_widget.js") > 0) print line; flag=0; next} 1' "$GUI_FILE" > /tmp/pvemanagerlib_patched.js
    mv /tmp/pvemanagerlib_patched.js "$GUI_FILE"
    rm /tmp/thermal_widget.js
fi

# 5. Restart the Proxmox Web Service
echo "-> Restarting pveproxy service..."
systemctl restart pveproxy

echo "--- Installation Complete! ---"
echo "Please hard-refresh your browser (Ctrl + F5 or Cmd + Shift + R)."
