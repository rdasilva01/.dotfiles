#!/usr/bin/env bash
# =============================================================================
# 03 - Install tmux and deploy .tmux.conf
# =============================================================================
set -euo pipefail

ACTUAL_USER="${ACTUAL_USER:-${SUDO_USER:-$USER}}"
ACTUAL_HOME=$(eval echo "~$ACTUAL_USER")
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

echo "[tmux] Installing tmux..."
apt-get install -y tmux

echo "[tmux] Deploying .tmux.conf..."
cp "$DOTFILES_DIR/configs/tmux/.tmux.conf" "$ACTUAL_HOME/.tmux.conf"
chown "$ACTUAL_USER:$ACTUAL_USER" "$ACTUAL_HOME/.tmux.conf"

echo "[tmux] Done."
