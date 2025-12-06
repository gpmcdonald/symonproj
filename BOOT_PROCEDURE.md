\
# Symon Boot Procedure (Debian 13 Trixie)

This document explains how to use the Symon First Boot Kit on a fresh Debian 13 (KDE) machine.

## 1. Install Debian 13 (KDE)

- Disable **Secure Boot**
- Install Debian 13 “Trixie” with KDE
- Create your user (with sudo access)

## 2. Clone the repo

```bash
git clone git@github.com:YourUser/symon-first-boot.git
cd symon-first-boot
```

## 3. Run the first-boot script

```bash
chmod +x first_boot_symon.sh
sudo ./first_boot_symon.sh
```

This will:

- Update & upgrade via apt
- Install Nala and switch to it
- Enable `contrib`, `non-free`, `non-free-firmware`, `trixie-backports`
- Remove and block snapd
- Optionally remove flatpak
- Install NVIDIA 550 (proprietary DKMS)
- Install SSH + XRDP
- Install dev tools and Git
- Install Visual Studio Code
- Install Python 3 + venv + pip
- Install Yocto/Poky dependencies
- Install Caddy
- Create GitHub SSH keys and test
- Optionally clone your main repo
- Install SyMon OS Switcher
- Install Miniconda + `symon-dev` env
- Install PyCharm Community and launcher
- Install SyMon Developer Menu
- Create `/var/www/index.html` (SyMoNeuRaL Under Construction page)

## 4. Reboot and verify

```bash
sudo reboot
```

After reboot:

```bash
nvidia-smi
```

You should see your GPU and driver info.

Open a browser to your machine’s IP or hostname. You should see the **SyMoNeuRaL – Under Construction** page, assuming your web server serves `/var/www/index.html`.

## 5. Apply QOL tweaks

```bash
chmod +x symon_qol_tweaks.sh
sudo ./symon_qol_tweaks.sh
```

## 6. Next Steps

- Use **SyMon Developer Menu** to launch VS Code, PyCharm, Konsole, etc.
- Configure Conda environments per project
- Install a Stable Diffusion stack in a dedicated Conda env
- Configure Caddy to route traffic to SyMoNeuRaL backend/frontend
