#!/usr/bin/env bash
# =============================================================================
# 02 - Install Terminator and deploy its config
# =============================================================================
set -euo pipefail

ACTUAL_USER="${ACTUAL_USER:-${SUDO_USER:-$USER}}"
ACTUAL_HOME=$(eval echo "~$ACTUAL_USER")
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

echo "[terminator] Installing Terminator..."
apt-get install -y terminator

echo "[terminator] Deploying config..."
CONFIG_DIR="$ACTUAL_HOME/.config/terminator"
sudo -u "$ACTUAL_USER" mkdir -p "$CONFIG_DIR"
cp "$DOTFILES_DIR/configs/terminator/config" "$CONFIG_DIR/config"
chown "$ACTUAL_USER:$ACTUAL_USER" "$CONFIG_DIR/config"

echo "[terminator] Done."
echo ""
echo "[terminator] NOTE: To set Terminator as default terminal, follow the"
echo "             manual steps in the README (GNOME Settings > Keyboard)."
