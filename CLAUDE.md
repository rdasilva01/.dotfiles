# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Personal dotfiles for setting up a terminal environment on Ubuntu 22.04+ (GNOME/Wayland). The repo installs and configures: JetBrains Mono Nerd Font, Terminator, tmux, tmuxinator, Oh My Bash (with a custom `cvar` powerline theme), and a Nautilus "Open Terminator Here" context-menu extension.

## Running / testing changes

```bash
sudo bash install.sh
```

This is the only entry point. It runs each script in `scripts/` in order (01–06). Scripts are individually idempotent-ish but not designed to be re-run selectively in isolation — running a single script directly is fine for quick iteration (e.g. `sudo bash scripts/02_terminator.sh`), but it expects `ACTUAL_USER`, `ACTUAL_HOME`, and `DOTFILES_DIR` env vars to be set (install.sh exports these; standalone scripts fall back to deriving them via `${SUDO_USER:-$USER}` and relative paths).

There is no automated test suite, linter, or build step. "Testing" a change means running the relevant script (often in a throwaway VM/container since it installs system packages and mutates `~/.bashrc`, `~/.config`, etc.) and visually confirming the result (e.g. opening Terminator, checking the prompt renders correctly).

## Architecture

- **`install.sh`** — orchestrator. Detects the real user (handles `sudo`), exports `ACTUAL_USER`/`ACTUAL_HOME`/`DOTFILES_DIR`, then runs `scripts/01_*.sh` through `scripts/06_*.sh` in sequence.
- **`scripts/NN_*.sh`** — each installs one tool and deploys its config from `configs/`. All run with `set -euo pipefail`, install via `apt-get`/`gem`/`curl`, and `chown` deployed files back to `$ACTUAL_USER` (since the overall script runs as root via `sudo`).
- **`configs/`** — static config files copied verbatim by the scripts (`terminator/config`, `tmux/.tmux.conf`, `nautilus/open-terminator.py`).

### The `cvar` Oh My Bash theme (`scripts/05_ohmybash.sh`)

This is the most complex script — it generates `~/.oh-my-bash/custom/themes/cvar/cvar.theme.sh` via a heredoc rather than copying a static file. Key points if modifying:

- Builds on `themes/powerline/powerline.base.sh`.
- Three segments via `POWERLINE_PROMPT="user_info cwd scm"`: `user@host` (near-black bg), `~/folder` (dark blue bg), git branch (green if clean / gold if dirty).
- Powerline glyphs (arrow `\xee\x82\xb0`, branch icon `\xee\x82\xa0`) are written with `printf` and substituted into the heredoc as `$ARROW`/`$BRANCH_ICON` — this avoids encoding issues with editors/VCS mangling raw UTF-8 in the script.
- `PROMPT_CHAR` must use `:=` not `:-` (see comment in script) or `POWERLINE_PROMPT_CHAR` stays unset.
- `__powerline_scm_prompt` strips the trailing detail text (`U:1`, `S:1`, `{1}`) that `scm_prompt_vars` appends to `SCM_BRANCH`, since branch names contain no spaces.
- The script is idempotent for the Oh My Bash install itself (skips clone if `~/.oh-my-bash` exists) but always re-writes the theme file and re-sets `OSH_THEME` in `.bashrc`.

## Important constraints

- Oh My Bash's installer **replaces `~/.bashrc`**, backing up the original to `~/.bashrc.omb-backup-<date>`. The repo does not (and intentionally does not) auto-restore user-specific lines (PATH exports, ROS sourcing, custom aliases, nvm/pyenv init, etc.) — this is a manual post-install step documented in the README, by design.
- Setting Terminator as the default terminal / `Ctrl+Alt+T` binding is also a manual GNOME Settings step, not automated.
- tmuxinator project files (`~/.tmuxinator/`) are explicitly not managed by this repo.
