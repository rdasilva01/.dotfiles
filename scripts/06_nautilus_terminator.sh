#!/usr/bin/env bash
# =============================================================================
# 06 - Nautilus "Open Terminator Here" extension
# =============================================================================
set -euo pipefail

ACTUAL_USER="${ACTUAL_USER:-${SUDO_USER:-$USER}}"
ACTUAL_HOME=$(eval echo "~$ACTUAL_USER")
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

echo "[nautilus-terminator] Removing gnome-terminal Nautilus extension..."
apt-get remove -y nautilus-extension-gnome-terminal 2>/dev/null || true

echo "[nautilus-terminator] Installing python3-nautilus..."
apt-get install -y python3-nautilus

echo "[nautilus-terminator] Deploying extension..."
EXT_DIR="$ACTUAL_HOME/.local/share/nautilus-python/extensions"
sudo -u "$ACTUAL_USER" mkdir -p "$EXT_DIR"
cp "$DOTFILES_DIR/configs/nautilus/open-terminator.py" "$EXT_DIR/open-terminator.py"
chown "$ACTUAL_USER:$ACTUAL_USER" "$EXT_DIR/open-terminator.py"

echo "[nautilus-terminator] Restarting Nautilus..."
sudo -u "$ACTUAL_USER" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u "$ACTUAL_USER")/bus" \
  nautilus -q 2>/dev/null || true

echo "[nautilus-terminator] Done."
