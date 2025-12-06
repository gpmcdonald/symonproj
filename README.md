\
# Symon First Boot Kit

This repository contains the setup scripts used to prepare a fresh **Debian 13 “Trixie” (KDE)** system for the SyMoNeuRaL project.

It is designed for:

- Offline-first operation  
- NVIDIA-accelerated AI work (Stable Diffusion, etc.)  
- SyMoNeuRaL backend/frontend development  
- SymonOS / hypervisor experiments in the future  

## Files

### `first_boot_symon.sh`
Main provisioning script. It:

- Updates the system (apt → nala)
- Enables `contrib`, `non-free`, `non-free-firmware`, and backports
- Removes and blocks snapd
- Optionally removes Flatpak
- Installs NVIDIA 550 (proprietary DKMS)
- Installs OpenSSH server + XRDP
- Installs dev tools and Git
- Installs Visual Studio Code (Microsoft repo)
- Installs Python 3 + venv + pip
- Installs Yocto/Poky dependencies
- Installs Caddy reverse proxy
- Sets up GitHub SSH keys and optional project clone
- Installs SyMon OS Switcher (Windows <-> Debian)
- Installs Miniconda + `symon-dev` Conda env
- Installs PyCharm Community + launcher
- Installs SyMon Developer Menu
- Creates `/var/www/index.html` with a SyMoNeuRaL “Under Construction” placeholder page

### `symon_qol_tweaks.sh`
Quality-of-life tuning:

- Sysctl: lower swappiness, higher inotify watch limit
- UFW firewall: deny incoming, allow outgoing, allow SSH
- Bash aliases
- Journald size limits

### `symoneural_placeholder.sh`
Standalone helper to recreate the SyMoNeuRaL “Under Construction” page at `/var/www/index.html`.

### `BOOT_PROCEDURE.md`
Detailed walkthrough of the first boot flow and verification steps.

### `symon-logo.svg`
Simple vector logo for Symon / SyMoNeuRaL that can be used as an app icon or repo artwork.

### `debian/` (packaging skeleton)
Minimal structure for building a `.deb` package that installs these scripts to `/usr/local/share/symon-first-boot`.

## Quick Start

```bash
git clone git@github.com:YourUser/symon-first-boot.git
cd symon-first-boot

chmod +x first_boot_symon.sh symon_qol_tweaks.sh symoneural_placeholder.sh

sudo ./first_boot_symon.sh
sudo reboot

# After reboot
nvidia-smi
sudo ./symon_qol_tweaks.sh
```

Then point your web server at `/var/www` and you should see:

> SyMoNeuRaL – Under Construction
