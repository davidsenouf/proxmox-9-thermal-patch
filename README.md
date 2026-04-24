# Proxmox 9.x Thermal UI Patch

![Proxmox 9 Thermal Dashboard](PVEScreenshot.png)

A lightweight, robust script to display CPU temperatures (including AMD Threadripper `k10temp` and Intel `coretemp`) directly on the Proxmox 9.x Web GUI Summary page.

## Why this exists
Proxmox 9.x overhauled its underlying OS (Debian 13) and Web GUI structure. Older, popular thermal scripts silently fail because the JavaScript line numbers and block structures in `pvemanagerlib.js` have changed. This script safely targets the new Proxmox 9 API and injects a dynamic thermal widget without relying on rigid line numbers.

## Prerequisites
Your Proxmox host must have `lm-sensors` installed and configured to read your motherboard's thermal probes. Run this in your Proxmox shell:

```bash
apt update && apt install lm-sensors -y
sensors-detect --auto
```

## Installation
Run this single command directly in your **Proxmox Host shell** (do not run this inside a VM or LXC container):

```bash
bash -c "$(wget -qO - https://raw.githubusercontent.com/YOUR-USERNAME/proxmox-9-thermal-patch/main/install.sh)"
```

**Post-Install Step:** Once the script finishes, you must force a hard refresh in your web browser to load the new JavaScript:
* **Windows / Linux:** Press `Ctrl + F5`
* **Mac:** Press `Cmd + Shift + R`

## Uninstallation
If you ever want to completely remove the patch and restore your original Proxmox Web GUI files, run this command:

```bash
bash -c "$(wget -qO - https://raw.githubusercontent.com/YOUR-USERNAME/proxmox-9-thermal-patch/main/uninstall.sh)"
```

*(Remember to hard-refresh your browser again after uninstalling).*
