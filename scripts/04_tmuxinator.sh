#!/usr/bin/env bash
# =============================================================================
# 04 - Install tmuxinator
# Requires Ruby. Installs via gem (gets latest version).
# =============================================================================
set -euo pipefail

echo "[tmuxinator] Installing Ruby and tmuxinator..."
apt-get install -y ruby-full
gem install tmuxinator

echo "[tmuxinator] Done."
echo "[tmuxinator] Your tmuxinator project files (~/.tmuxinator/) are not"
echo "             managed by dotfiles — back them up separately if needed."
