\
#!/usr/bin/env bash
# Symon First-Boot Script for Debian 13 "Trixie" (KDE Plasma)
# Garrett's offline-first, NVIDIA-ready dev baseline.

set -e

echo "=== Symon First-Boot Script (Debian 13 Trixie) ==="
echo

if [ "$(id -u)" -ne 0 ]; then
  echo "ERROR: Please run this script with sudo or as root."
  exit 1
fi

if ! grep -qi "trixie" /etc/os-release; then
  echo "WARNING: /etc/os-release does not mention 'trixie'."
  echo "This script is tailored for Debian 13 (Trixie)."
  echo "Press Ctrl+C to abort if this is wrong, or Enter to continue anyway."
  read -r _
fi

REAL_USER="$(logname)"
REAL_HOME="$(eval echo "~$REAL_USER")"

# ----------------------------------------------------
# 1. Initial apt update/upgrade
# ----------------------------------------------------
echo
echo ">> [1] apt update/upgrade..."
apt update
apt upgrade -y

# ----------------------------------------------------
# 2. Install Nala and fetch mirrors
# ----------------------------------------------------
echo
echo ">> [2] Install Nala and fetch mirrors..."
apt install -y nala
nala fetch
echo ">> Using Nala for the rest of this script."

# ----------------------------------------------------
# 3. Enable contrib / non-free / non-free-firmware / backports
# ----------------------------------------------------
echo
echo ">> [3] Enable contrib, non-free, non-free-firmware, backports..."

sed -i 's/main/main contrib non-free non-free-firmware/g' /etc/apt/sources.list || true

if ! grep -q "trixie-backports" /etc/apt/sources.list; then
  echo "deb http://deb.debian.org/debian trixie-backports main contrib non-free non-free-firmware" \
    | tee -a /etc/apt/sources.list
fi

nala update

# ----------------------------------------------------
# 4. Remove Snap and block it
# ----------------------------------------------------
echo
echo ">> [4] Removing snapd (if present) and blocking it..."

systemctl stop snapd 2>/dev/null || true
systemctl disable snapd 2>/dev/null || true
nala purge -y snapd || true
rm -rf "$REAL_HOME/snap" /snap /var/snap /var/lib/snapd /var/cache/snapd || true

cat >/etc/apt/preferences.d/nosnap.pref <<'EOF'
Package: snapd
Pin: release *
Pin-Priority: -10
EOF

echo ">> Snap removed/blocked."

# ----------------------------------------------------
# 5. Remove Flatpak (optional, offline-first)
# ----------------------------------------------------
echo
echo ">> [5] Removing Flatpak (optional)..."
nala purge -y flatpak || true
rm -rf /var/lib/flatpak "$REAL_HOME/.local/share/flatpak" || true
echo ">> Flatpak removed if present."

# ----------------------------------------------------
# 6. Install NVIDIA 550 (proprietary DKMS)
# ----------------------------------------------------
echo
echo ">> [6] Installing NVIDIA 550 driver (proprietary DKMS)..."
echo "   Assumes Secure Boot is OFF."

nala install -y "linux-headers-$(uname -r)"
nala install -y nvidia-kernel-dkms nvidia-driver firmware-misc-nonfree

echo ">> NVIDIA driver installed."
echo "   After reboot, run: nvidia-smi"

# ----------------------------------------------------
# 7. SSH + XRDP
# ----------------------------------------------------
echo
echo ">> [7] Installing OpenSSH server + XRDP..."

nala install -y openssh-server xrdp
systemctl enable ssh --now
systemctl enable xrdp --now

# ----------------------------------------------------
# 8. Dev tools + Git
# ----------------------------------------------------
echo
echo ">> [8] Installing dev tools + Git..."

nala install -y build-essential git curl wget htop unzip xz-utils ca-certificates

GIT_NAME="Garrett"
GIT_EMAIL="youremail@example.com"   # TODO: change to real GitHub email

git config --global user.name "$GIT_NAME" || true
git config --global user.email "$GIT_EMAIL" || true

# ----------------------------------------------------
# 9. Visual Studio Code (Microsoft repo)
# ----------------------------------------------------
echo
echo ">> [9] Installing Visual Studio Code..."

wget -qO- https://packages.microsoft.com/keys/microsoft.asc \
  | gpg --dearmor \
  | tee /usr/share/keyrings/packages.microsoft.gpg >/dev/null

cat >/etc/apt/sources.list.d/vscode.list <<'EOF'
deb [arch=amd64,arm64,armhf signed-by=/usr/share/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main
EOF

nala update
nala install -y code

# ----------------------------------------------------
# 10. System Python
# ----------------------------------------------------
echo
echo ">> [10] Installing Python 3 + venv + pip..."
nala install -y python3 python3-venv python3-pip

# ----------------------------------------------------
# 11. Yocto / Poky build dependencies
# ----------------------------------------------------
echo
echo ">> [11] Installing Yocto/Poky build dependencies..."

nala install -y \
  gawk wget git-core diffstat unzip texinfo gcc build-essential \
  chrpath socat cpio python3 python3-pip python3-pexpect xz-utils \
  debianutils iputils-ping python3-git python3-jinja2 libegl1-mesa \
  libsdl1.2-dev pylint xterm

# ----------------------------------------------------
# 12. Caddy reverse proxy
# ----------------------------------------------------
echo
echo ">> [12] Installing Caddy..."

nala install -y debian-keyring debian-archive-keyring apt-transport-https

curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' \
  | gpg --dearmor \
  | tee /usr/share/keyrings/caddy-stable-archive-keyring.gpg >/dev/null

cat >/etc/apt/sources.list.d/caddy-stable.list <<'EOF'
deb [signed-by=/usr/share/keyrings/caddy-stable-archive-keyring.gpg] https://dl.cloudsmith.io/public/caddy/stable/deb/debian any-version main
EOF

nala update
nala install -y caddy

# ----------------------------------------------------
# 13. GitHub SSH + optional clone
# ----------------------------------------------------
echo
echo ">> [13] Setting up GitHub SSH key..."

SSH_KEY="$REAL_HOME/.ssh/id_ed25519"
SSH_EMAIL="youremail@example.com"  # TODO: real GitHub email

mkdir -p "$REAL_HOME/.ssh"
chmod 700 "$REAL_HOME/.ssh"

if [ ! -f "$SSH_KEY" ]; then
  sudo -u "$REAL_USER" ssh-keygen -t ed25519 -C "$SSH_EMAIL" -f "$SSH_KEY" -N ""
else
  echo ">> SSH key already exists at $SSH_KEY"
fi

echo
echo "==== COPY THIS SSH KEY TO GITHUB ===="
sudo -u "$REAL_USER" cat "$SSH_KEY.pub"
echo "====================================="
echo "Add it to GitHub → Settings → SSH and GPG keys → New SSH key."
echo "Press Enter when done (or to continue anyway)."
read -r _

echo ">> Testing GitHub SSH..."
sudo -u "$REAL_USER" ssh -T git@github.com || true

echo
echo ">> [13b] Optional: clone main repo..."

PROJECT_ROOT="$REAL_HOME/Projects"
GITHUB_REPO="git@github.com:YourUser/YourRepo.git"   # TODO: set real repo

mkdir -p "$PROJECT_ROOT"
cd "$PROJECT_ROOT"

if [ "$GITHUB_REPO" != "git@github.com:YourUser/YourRepo.git" ]; then
  if [ ! -d "$(basename "$GITHUB_REPO" .git)" ]; then
    sudo -u "$REAL_USER" git clone "$GITHUB_REPO"
  else
    echo ">> Repo dir already exists, skipping clone."
  fi
else
  echo ">> GITHUB_REPO still default placeholder; update script later."
fi

# ----------------------------------------------------
# 14. SyMon OS Switcher (Windows <-> Debian)
# ----------------------------------------------------
echo
echo ">> [14] Installing SyMon OS Switcher..."

nala install -y efibootmgr kdialog

WINDOWS_BOOT_ID="$(efibootmgr | awk '/Windows Boot Manager/ {gsub(\"Boot\",\"\",$1); gsub(\"\\*\",\"\",$1); print $1; exit}')"

if [ -z "$WINDOWS_BOOT_ID" ]; then
  echo "WARNING: Windows Boot Manager not detected; defaulting WINDOWS_ID=0000."
  WINDOWS_BOOT_ID="0000"
else
  echo ">> Windows Boot Manager detected as Boot$WINDOWS_BOOT_ID"
fi

cat >/usr/local/sbin/symon-os-switch-root <<EOF
#!/bin/bash
WINDOWS_ID="$WINDOWS_BOOT_ID"
case "\$1" in
  windows)
    efibootmgr -n "\$WINDOWS_ID"
    reboot
    ;;
  debian)
    reboot
    ;;
  *)
    exit 0
    ;;
esac
EOF

chmod +x /usr/local/sbin/symon-os-switch-root

cat >/usr/local/bin/symon-os-switcher <<'EOF'
#!/bin/bash
choice=$(kdialog --title "SyMon OS Switcher" \
  --menu "Hey Garrett, what's the mission?" \
  windows "Reboot into Windows (one-time, for gaming)" \
  debian "Reboot into Debian (AI / dev)" \
  cancel "Cancel / stay put")

case "$choice" in
  windows)
    pkexec /usr/local/sbin/symon-os-switch-root windows
    ;;
  debian)
    pkexec /usr/local/sbin/symon-os-switch-root debian
    ;;
  *)
    exit 0
    ;;
esac
EOF

chmod +x /usr/local/bin/symon-os-switcher

mkdir -p "$REAL_HOME/.local/share/applications"

cat >"$REAL_HOME/.local/share/applications/symon-os-switcher.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=SyMon OS Switcher
Comment=Let SyMon reboot you into Windows or Debian
Exec=/usr/local/bin/symon-os-switcher
Icon=system-switch-user
Terminal=false
Categories=System;
EOF

chown "$REAL_USER":"$REAL_USER" "$REAL_HOME/.local/share/applications/symon-os-switcher.desktop"

# ----------------------------------------------------
# 15. Miniconda + symon-dev env
# ----------------------------------------------------
echo
echo ">> [15] Installing Miniconda + symon-dev env (non-interactive)..."

if sudo -u "$REAL_USER" command -v conda >/dev/null 2>&1; then
  echo ">> Conda already installed; skipping Miniconda."
else
  MINICONDA_URL="https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh"
  MINICONDA_INSTALLER="/tmp/miniconda.sh"

  wget -O "$MINICONDA_INSTALLER" "$MINICONDA_URL"
  chmod +x "$MINICONDA_INSTALLER"
  sudo -u "$REAL_USER" "$MINICONDA_INSTALLER" -b -p "$REAL_HOME/miniconda3"

  sudo -u "$REAL_USER" "$REAL_HOME/miniconda3/bin/conda" init bash || true
  sudo -u "$REAL_USER" "$REAL_HOME/miniconda3/bin/conda" create -y -n symon-dev python=3.11 || true
fi

# ----------------------------------------------------
# 16. PyCharm Community + launcher
# ----------------------------------------------------
echo
echo ">> [16] Installing PyCharm Community..."

PYCHARM_URL="https://download.jetbrains.com/python/pycharm-community-2024.2.tar.gz"
PYCHARM_TGZ="/tmp/pycharm-community.tar.gz"
PYCHARM_APPS_DIR="$REAL_HOME/apps"

mkdir -p "$PYCHARM_APPS_DIR"
chown "$REAL_USER":"$REAL_USER" "$PYCHARM_APPS_DIR"

wget -O "$PYCHARM_TGZ" "$PYCHARM_URL"
sudo -u "$REAL_USER" tar xzf "$PYCHARM_TGZ" -C "$PYCHARM_APPS_DIR"

PYCHARM_EXTRACTED="$(find "$PYCHARM_APPS_DIR" -maxdepth 1 -type d -name "pycharm-community-*" | head -n 1)"

if [ -n "$PYCHARM_EXTRACTED" ]; then
  ln -sf "$PYCHARM_EXTRACTED/bin/pycharm.sh" /usr/local/bin/pycharm-symon

  cat >"$REAL_HOME/.local/share/applications/pycharm-symon.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=PyCharm (SyMon)
Comment=PyCharm Community for SyMoNeuRaL dev
Exec=/usr/local/bin/pycharm-symon
Icon=pycharm
Terminal=false
Categories=Development;IDE;
EOF

  chown "$REAL_USER":"$REAL_USER" "$REAL_HOME/.local/share/applications/pycharm-symon.desktop"
else
  echo "WARNING: PyCharm folder not found after extraction."
fi

# ----------------------------------------------------
# 17. SyMon Developer Menu
# ----------------------------------------------------
echo
echo ">> [17] Installing SyMon Developer Menu..."

cat >/usr/local/bin/symon-dev-menu <<'EOF'
#!/bin/bash
choice=$(kdialog --title "SyMon Developer Menu" \
  --menu "What do you want to launch?" \
  code "Visual Studio Code" \
  pycharm "PyCharm (SyMon)" \
  konsole "Konsole Terminal" \
  dolphin "Dolphin File Manager" \
  os_switcher "SyMon OS Switcher" \
  cancel "Cancel")

case "$choice" in
  code)
    nohup code >/dev/null 2>&1 &
    ;;
  pycharm)
    nohup pycharm-symon >/dev/null 2>&1 &
    ;;
  konsole)
    nohup konsole >/dev/null 2>&1 &
    ;;
  dolphin)
    nohup dolphin >/dev/null 2>&1 &
    ;;
  os_switcher)
    nohup symon-os-switcher >/dev/null 2>&1 &
    ;;
  *)
    exit 0
    ;;
esac
EOF

chmod +x /usr/local/bin/symon-dev-menu

cat >"$REAL_HOME/.local/share/applications/symon-dev-menu.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=SyMon Developer Menu
Comment=Central launcher for SyMon dev tools
Exec=/usr/local/bin/symon-dev-menu
Icon=system-run
Terminal=false
Categories=Development;System;
EOF

chown "$REAL_USER":"$REAL_USER" "$REAL_HOME/.local/share/applications/symon-dev-menu.desktop"

# ----------------------------------------------------
# 18. SyMoNeuRaL "Under Construction" placeholder
# ----------------------------------------------------
echo
echo ">> [18] Creating SyMoNeuRaL placeholder at /var/www/index.html ..."

WEB_ROOT="/var/www"
INDEX_FILE="$WEB_ROOT/index.html"

mkdir -p "$WEB_ROOT"

cat >"$INDEX_FILE" <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>SyMoNeuRaL - Under Construction</title>
  <style>
    body {
      margin: 0;
      padding: 0;
      background: #020617;
      color: #e5e7eb;
      font-family: system-ui, -apple-system, "Segoe UI", sans-serif;
      display: flex;
      align-items: center;
      justify-content: center;
      height: 100vh;
    }
    .card {
      text-align: center;
      padding: 2.5rem 3rem;
      border-radius: 1.25rem;
      background: radial-gradient(circle at top, #1f2937, #020617);
      box-shadow: 0 24px 60px rgba(15, 23, 42, 0.9);
      border: 1px solid rgba(148, 163, 184, 0.25);
    }
    h1 {
      margin: 0 0 0.5rem;
      font-size: 2rem;
      letter-spacing: 0.06em;
      text-transform: uppercase;
      color: #a5b4fc;
    }
    h2 {
      margin: 0 0 1rem;
      font-size: 1.1rem;
      font-weight: 500;
      color: #e5e7eb;
    }
    p {
      margin: 0;
      font-size: 0.95rem;
      color: #9ca3af;
    }
    .tagline {
      margin-top: 1.25rem;
      font-size: 0.8rem;
      text-transform: uppercase;
      letter-spacing: 0.22em;
      color: #6b7280;
    }
  </style>
</head>
<body>
  <div class="card">
    <h1>SyMoNeuRaL</h1>
    <h2>Under Construction</h2>
    <p>Your offline-first AI workspace is coming online soon.</p>
    <p class="tagline">Symon is configuring the system…</p>
  </div>
</body>
</html>
EOF

echo ">> Placeholder created at $INDEX_FILE"

echo
echo "=== Symon First-Boot Script Complete ==="
echo "Recommended: reboot now, then run 'nvidia-smi' and hit your web root."
