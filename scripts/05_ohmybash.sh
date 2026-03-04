#!/usr/bin/env bash
# =============================================================================
# 05 - Install Oh My Bash and deploy the cvar custom theme
# =============================================================================
set -euo pipefail

ACTUAL_USER="${ACTUAL_USER:-${SUDO_USER:-$USER}}"
ACTUAL_HOME=$(eval echo "~$ACTUAL_USER")

OMB_DIR="$ACTUAL_HOME/.oh-my-bash"
THEME_DIR="$OMB_DIR/custom/themes/cvar"
BASHRC="$ACTUAL_HOME/.bashrc"

# ── Install Oh My Bash ────────────────────────────────────────────────────────
if [[ -d "$OMB_DIR" ]]; then
  echo "[ohmybash] Oh My Bash already installed at $OMB_DIR, skipping clone."
else
  echo "[ohmybash] Installing Oh My Bash..."
  sudo -u "$ACTUAL_USER" bash -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmybash/oh-my-bash/master/tools/install.sh) --unattended"
  echo "[ohmybash] Oh My Bash installed."
  echo ""
  echo "[ohmybash] IMPORTANT: Oh My Bash backed up your previous ~/.bashrc."
  echo "           See the README for instructions on restoring your settings."
fi

# ── Deploy custom theme ───────────────────────────────────────────────────────
echo "[ohmybash] Deploying cvar theme..."
sudo -u "$ACTUAL_USER" mkdir -p "$THEME_DIR"

# Unicode glyphs written via printf to survive any editor/VCS encoding.
# U+E0B0 = powerline right arrow (separator)
# U+E0A0 = powerline branch icon
ARROW=$(printf '\xee\x82\xb0')
BRANCH_ICON=$(printf '\xee\x82\xa0')

sudo -u "$ACTUAL_USER" bash -c "cat > '$THEME_DIR/cvar.theme.sh'" << THEME_EOF
#! bash oh-my-bash.module
#
# Custom theme: cvar
# Layout: [user@host] > [ folder] > [ branch] (green=clean, gold=dirty)

source "\$OSH/themes/powerline/powerline.base.sh"

# := sets POWERLINE_PROMPT_CHAR (read by powerline.base.sh internals).
# Do NOT use :- here — it would leave POWERLINE_PROMPT_CHAR unset.
PROMPT_CHAR=\${POWERLINE_PROMPT_CHAR:="$ARROW"}
POWERLINE_LEFT_SEPARATOR=\${POWERLINE_LEFT_SEPARATOR:="$ARROW"}

# Segment 1: user@host  BG: #191919  FG: white (255)
USER_INFO_THEME_PROMPT_COLOR="#191919"
USER_INFO_THEME_PROMPT_SECONDARY_COLOR=255

function __powerline_user_info_prompt {
  _omb_util_print " \${USER}@\${HOSTNAME}|\${USER_INFO_THEME_PROMPT_COLOR}|\${USER_INFO_THEME_PROMPT_SECONDARY_COLOR}"
}

# Segment 2: folder  BG: #12488b  FG: white (255)
CWD_THEME_PROMPT_COLOR="#12488b"
CWD_THEME_PROMPT_FG=255

function __powerline_cwd_prompt {
  _omb_util_print " \$(pwd | sed "s|^\${HOME}|~|")|\${CWD_THEME_PROMPT_COLOR}|\${CWD_THEME_PROMPT_FG}"
}

# Segment 3: git branch
# Clean -> BG: 34  (green #00af00)  FG: 232 (near-black)
# Dirty -> BG: 214 (gold  #ffaf00)  FG: 232 (near-black)
#
# SCM_GIT_SHOW_DETAILS stays true (default) so SCM_DIRTY is populated.
# We strip the appended detail text (U:1, S:1, {1}) from SCM_BRANCH ourselves.
SCM_NONE_CHAR=""
SCM_GIT_CHAR="$BRANCH_ICON "
SCM_THEME_PROMPT_CLEAN=""
SCM_THEME_PROMPT_DIRTY=""
SCM_THEME_PROMPT_CLEAN_COLOR=34
SCM_THEME_PROMPT_DIRTY_COLOR=214
SCM_THEME_PROMPT_FG=232

function __powerline_scm_prompt {
  local color scm_prompt=""
  scm_prompt_vars
  if [[ "\${SCM_NONE_CHAR}" != "\${SCM_CHAR}" ]]; then
    # Strip counts/stash appended after the branch name (no spaces in branch names)
    local branch="\${SCM_BRANCH%% *}"
    if [[ "\${SCM_DIRTY}" -ge 1 ]]; then
      color=\${SCM_THEME_PROMPT_DIRTY_COLOR}
    else
      color=\${SCM_THEME_PROMPT_CLEAN_COLOR}
    fi
    if [[ "\${SCM_GIT_CHAR}" == "\${SCM_CHAR}" ]]; then
      scm_prompt="\${SCM_CHAR}\${branch}"
    fi
    _omb_util_print "\${scm_prompt}|\${color}|\${SCM_THEME_PROMPT_FG}"
  fi
}

POWERLINE_PROMPT="user_info cwd scm"

function _omb_theme_PROMPT_COMMAND { __powerline_prompt_command "\$@"; }
_omb_util_add_prompt_command _omb_theme_PROMPT_COMMAND
THEME_EOF

# ── Set theme in .bashrc ──────────────────────────────────────────────────────
echo "[ohmybash] Setting OSH_THEME=cvar in .bashrc..."
if grep -q 'OSH_THEME=' "$BASHRC"; then
  sed -i 's/^OSH_THEME=.*/OSH_THEME="cvar"/' "$BASHRC"
else
  echo 'OSH_THEME="cvar"' >> "$BASHRC"
fi
chown "$ACTUAL_USER:$ACTUAL_USER" "$BASHRC"

echo "[ohmybash] Done."
