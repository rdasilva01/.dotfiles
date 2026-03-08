# dotfiles

Personal terminal environment setup for Ubuntu 22.04+ (GNOME/Wayland).

## What gets installed

| Script | Installs | Configures |
|--------|----------|------------|
| `01_nerdfonts.sh` | JetBrains Mono Nerd Font | `~/.local/share/fonts/NerdFonts/` |
| `02_terminator.sh` | Terminator terminal emulator | `~/.config/terminator/config` |
| `03_tmux.sh` | tmux | `~/.tmux.conf` |
| `04_tmuxinator.sh` | tmuxinator (via gem) | — |
| `05_ohmybash.sh` | Oh My Bash + cvar theme | `~/.oh-my-bash/`, `~/.bashrc` |
| `06_nautilus_terminator.sh` | python3-nautilus | `~/.local/share/nautilus-python/extensions/` |

## Prompt theme (`cvar`)

Three powerline segments separated by `>` arrows:

```
 user@host   ~/folder    branch     ← clean (green)
 user@host   ~/folder    branch     ← dirty (gold)
```

| Segment | Background | Foreground |
|---------|-----------|------------|
| `user@host` | `#191919` (near-black) | white |
| `folder` | `#12488b` (dark blue) | white |
| `git branch` | `#00af00` green / `#ffaf00` gold | near-black |

Nerd Fonts are required for the powerline arrows and icons to render correctly.

---

## How to install

```bash
sudo bash install.sh
```

The script detects your real user (via `$SUDO_USER`) so all user-level files
(fonts, theme, configs) are installed to your home directory, not root's.

---

## Next steps (manual — required after running install.sh)

### 1. Restore your previous `.bashrc` settings

Oh My Bash replaces `~/.bashrc` during installation and backs up the original to:

```
~/.bashrc.omb-backup-<date>
```

Open both files side by side and copy any personal settings you need into the
new `~/.bashrc` (after the `source "$OSH"/oh-my-bash.sh` line):

```bash
# Things typically worth restoring:
#   - export PATH=...
#   - source /opt/ros/.../setup.bash
#   - Project-specific environment variables
#   - Custom aliases
#   - Tool initializers (nvm, pyenv, conda, etc.)
```

> The installer does **not** do this automatically because only you know which
> lines belong in the new config and which were Ubuntu boilerplate.

### 2. Set Terminator as the default terminal

**System default** (used by Nautilus "Open Terminal", `xdg-open`, etc.):

```bash
sudo update-alternatives --set x-terminal-emulator /usr/bin/terminator
```

**`Ctrl+Alt+T` keyboard shortcut:**

1. Clear the built-in GNOME binding (it uses an array type on GNOME 42+):

   ```bash
   gsettings set org.gnome.settings-daemon.plugins.media-keys terminal "@as []"
   ```

2. Open **GNOME Settings → Keyboard → Keyboard Shortcuts → View and Customize
   Shortcuts → Custom Shortcuts → Add (+)**:

   | Field | Value |
   |-------|-------|
   | Name | `Terminal` |
   | Command | `terminator` |
   | Shortcut | `Ctrl+Alt+T` |

### 3. Apply the new shell config

```bash
source ~/.bashrc
```

Or simply open a new Terminator window.

---

## Troubleshooting

**Prompt arrows show as boxes (`□`)**
→ Terminator is not using the Nerd Font. Open Terminator preferences
  (*Edit → Preferences → Profiles → General*) and set the font to
  `JetBrainsMono Nerd Font Mono 12`.

**Git segment doesn't appear**
→ You are not inside a git repository. The segment only shows in git repos.

**"Open Terminator Here" not showing in Nautilus right-click**
→ Make sure `python3-nautilus` is installed and restart Nautilus: `nautilus -q && nautilus &`

**`ros2` / `as2` commands not found after install**
→ Your ROS/Aerostack2 sources weren't restored. Copy the relevant `source`
  lines from your old `~/.bashrc.omb-backup-*` into `~/.bashrc`.

---

## Structure

```
.dotfiles/
├── install.sh                  # Main entry point: sudo bash install.sh
├── scripts/
│   ├── 01_nerdfonts.sh
│   ├── 02_terminator.sh
│   ├── 03_tmux.sh
│   ├── 04_tmuxinator.sh
│   ├── 05_ohmybash.sh
│   └── 06_nautilus_terminator.sh
├── configs/
│   ├── terminator/
│   │   └── config
│   ├── tmux/
│   │   └── .tmux.conf
│   └── nautilus/
│       └── open-terminator.py
└── README.md
```

## Keeping dotfiles in version control

```bash
cd ~/.dotfiles
git init
git add .
git commit -m "Initial dotfiles"
git remote add origin <your-repo-url>
git push -u origin main
```
