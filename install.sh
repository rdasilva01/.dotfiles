#!/usr/bin/env bash
# =============================================================================
# DOTFILES INSTALLER
# Usage: sudo bash install.sh
# =============================================================================
set -euo pipefail

# Detect the real user (works when called with sudo)
ACTUAL_USER="${SUDO_USER:-$USER}"
ACTUAL_HOME=$(eval echo "~$ACTUAL_USER")
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

export ACTUAL_USER ACTUAL_HOME DOTFILES_DIR

echo "============================================="
echo "  Dotfiles installer"
echo "  User : $ACTUAL_USER"
echo "  Home : $ACTUAL_HOME"
echo "  From : $DOTFILES_DIR"
echo "============================================="
echo ""

SCRIPTS=(
  "scripts/01_nerdfonts.sh"
  "scripts/02_terminator.sh"
  "scripts/03_tmux.sh"
  "scripts/04_tmuxinator.sh"
  "scripts/05_ohmybash.sh"
  "scripts/06_nautilus_terminator.sh"
)

for script in "${SCRIPTS[@]}"; do
  echo "---------------------------------------------"
  echo "  Running: $script"
  echo "---------------------------------------------"
  bash "$DOTFILES_DIR/$script"
  echo ""
done

echo "============================================="
echo "  Installation complete!"
echo "  Open a new terminal (Terminator) and run:"
echo "    source ~/.bashrc"
echo "============================================="
