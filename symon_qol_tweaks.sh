\
#!/usr/bin/env bash
# Symon QOL Tweaks for Debian 13

set -e

if [ "$(id -u)" -ne 0 ]; then
  echo "ERROR: Run this with sudo."
  exit 1
fi

REAL_USER="$(logname)"
REAL_HOME="$(eval echo "~$REAL_USER")"

echo "=== Symon QOL Tweaks ==="

echo
echo ">> [1] sysctl tunings..."
cat >/etc/sysctl.d/99-symon-tuning.conf <<'EOF'
vm.swappiness=10
fs.inotify.max_user_watches=524288
EOF
sysctl -p /etc/sysctl.d/99-symon-tuning.conf

echo
echo ">> [2] UFW firewall..."
apt update
apt install -y ufw

ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
yes | ufw enable

echo
echo ">> [3] Bash aliases..."
sudo -u "$REAL_USER" bash -c "cat >> '$REAL_HOME/.bash_aliases' <<'EOF'
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
EOF
"

echo
echo ">> [4] Journald size limits..."
mkdir -p /etc/systemd/journald.conf.d
cat >/etc/systemd/journald.conf.d/99-symon.conf <<'EOF'
[Journal]
SystemMaxUse=500M
RuntimeMaxUse=250M
EOF

systemctl restart systemd-journald

echo
echo "=== Symon QOL Tweaks complete. ==="
