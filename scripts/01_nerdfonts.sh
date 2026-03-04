#!/usr/bin/env bash
# =============================================================================
# 01 - Install JetBrains Mono Nerd Font
# Installs to the user's local font directory (no sudo needed).
# =============================================================================
set -euo pipefail

ACTUAL_USER="${ACTUAL_USER:-${SUDO_USER:-$USER}}"
ACTUAL_HOME=$(eval echo "~$ACTUAL_USER")
FONT_DIR="$ACTUAL_HOME/.local/share/fonts/NerdFonts"
ZIP="/tmp/JetBrainsMono.zip"

echo "[nerdfonts] Installing JetBrains Mono Nerd Font..."

sudo -u "$ACTUAL_USER" mkdir -p "$FONT_DIR"

echo "[nerdfonts] Downloading..."
curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip \
  -o "$ZIP"

echo "[nerdfonts] Extracting..."
sudo -u "$ACTUAL_USER" unzip -qo "$ZIP" -d "$FONT_DIR"

echo "[nerdfonts] Rebuilding font cache..."
sudo -u "$ACTUAL_USER" fc-cache -fv > /dev/null 2>&1

rm -f "$ZIP"
echo "[nerdfonts] Done."
