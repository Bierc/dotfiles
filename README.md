# dotfiles

Personal dotfiles for a Linux desktop environment running i3wm on Ubuntu.

## Environment Overview

| Component | Choice |
|-----------|--------|
| WM | i3 |
| Bar | Polybar |
| Launcher | Rofi |
| Terminal | Alacritty |
| Editor | Neovim (LazyVim) |
| Shell | Zsh + Oh My Zsh + Powerlevel10k |
| Theme | Gruvbox Dark |
| Font | JetBrainsMono Nerd Font |
| Display manager | autorandr |
| File manager | Thunar |

## Structure

Files mirror the `$HOME` layout — symlink or copy to the same relative paths:

```
dotfiles/
├── .zshrc                         → ~/.zshrc
├── .p10k.zsh                      → ~/.p10k.zsh
├── .gtkrc-2.0                     → ~/.gtkrc-2.0
├── .yarnrc                        → ~/.yarnrc
└── .config/
    ├── i3/config                  → ~/.config/i3/config
    ├── polybar/
    │   ├── config.ini             → ~/.config/polybar/config.ini
    │   ├── launch.sh              → ~/.config/polybar/launch.sh
    │   └── calendar.sh            → ~/.config/polybar/calendar.sh
    ├── rofi/config.rasi           → ~/.config/rofi/config.rasi
    ├── alacritty/alacritty.toml   → ~/.config/alacritty/alacritty.toml
    ├── nvim/                      → ~/.config/nvim/
    ├── autorandr/                 → ~/.config/autorandr/
    ├── gtk-3.0/settings.ini       → ~/.config/gtk-3.0/settings.ini
    ├── git/ignore                 → ~/.config/git/ignore
    ├── btop/btop.conf             → ~/.config/btop/btop.conf
    ├── neofetch/config.conf       → ~/.config/neofetch/config.conf
    └── tmux.conf                  → ~/.config/tmux.conf
```

## Dependencies

### Required packages

```bash
# Core WM stack
sudo apt install i3 polybar rofi alacritty

# Shell
sudo apt install zsh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

# Oh My Zsh plugins (into ~/.oh-my-zsh/custom/plugins/)
git clone https://github.com/zsh-users/zsh-autosuggestions ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
git clone https://github.com/zsh-users/zsh-completions ~/.oh-my-zsh/custom/plugins/zsh-completions
git clone https://github.com/romkatv/powerlevel10k ~/.oh-my-zsh/custom/themes/powerlevel10k

# Neovim
sudo apt install neovim
# LazyVim bootstraps itself on first launch via .config/nvim/lua/config/lazy.lua

# Display / utilities
sudo apt install autorandr xss-lock nm-applet playerctl flameshot
sudo apt install thunar dex

# Polybar dependencies
sudo apt install gsimplecal pavucontrol

# i3 lock / session
sudo apt install i3lock xflock4

# btop, neofetch
sudo apt install btop neofetch

# tmux
sudo apt install tmux
```

### Fonts

**JetBrainsMono Nerd Font** is required by Alacritty, Polybar, and Neovim.

Download from: https://www.nerdfonts.com/font-downloads (search "JetBrainsMono")

Install to `~/.local/share/fonts/` then run `fc-cache -fv`.

### GTK theme

**Gruvbox-Dark** GTK theme is set in both `.gtkrc-2.0` and `.config/gtk-3.0/settings.ini`.

Install via: https://github.com/jmattheis/gruvbox-dark-gtk
or use `lxappearance` after placing the theme in `~/.themes/`.

**Icon theme**: `Yaru-bark-dark` (install with `sudo apt install yaru-theme-icon`).

## Autorandr profiles

| Profile | Description |
|---------|-------------|
| `home-1` | Laptop (1920×1200) + LG FULL HD monitor side-by-side |
| `office-1` | LG FULL HD above laptop (office monitor A) |
| `office-2` | LG FULL HD above laptop (office monitor B) |
| `office-above` | LG FULL HD above laptop (office monitor C) |

autorandr detects connected monitors by EDID fingerprint and applies the matching profile automatically.

## Zsh

- Theme: Powerlevel10k (config in `~/.p10k.zsh`)
- Plugins: `git`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `zsh-completions`
- Keybind: `Ctrl+Y` opens yazi file manager
- Helper functions: `s2h` (string→hex), `h2s` (hex→string)
- Requires: `miniconda3` at `~/miniconda3/` and `nvm` at `~/.nvm/`

## Neovim

Based on [LazyVim](https://www.lazyvim.org/). On first launch, `lazy.nvim` bootstraps itself and downloads all plugins.

- Colorscheme: Gruvbox (`ellisonleao/gruvbox.nvim`)
- Config entrypoint: `.config/nvim/init.lua`
- Custom plugins: `.config/nvim/lua/plugins/example.lua`
- Formatter config: `.config/nvim/stylua.toml` (2-space indent, 120 col width)

## Files intentionally excluded

| File | Reason |
|------|--------|
| `~/.npmrc` | Contains private GitLab registry auth token (`glpat-...`) |
| `~/.config/mcp/*.json` | Contains Grafana service account tokens and internal URLs |
| `~/.secret` | Unknown sensitive content |
| `~/.claude.json` | Claude Code session data |
| `~/.zsh_history` | Shell history |
| `~/.zcompdump*` | Auto-generated Zsh completion cache |
| `~/.config/alacritty/alacritty.toml.*.bak` | Backup file |
| `~/.config/nvim.bak/` | Neovim backup directory |
| `~/.config/gtk-3.0/bookmarks` | User-specific file paths |
| `~/.config/dconf/user` | Binary GSettings database |
| `~/.local/share/fonts/` | Font binaries — install from Nerd Fonts instead |
| `~/.oh-my-zsh/` | Managed by Oh My Zsh installer; plugins are git repos |

### Sensitive files to recreate manually

**`~/.npmrc`** — private npm registry (add your registry URL and auth token).

## Installation

```bash
git clone <repo-url> ~/git/dotfiles
cd ~/git/dotfiles
./install.sh
```

`install.sh` creates symlinks for every config, backing up any existing file or directory to `~/.dotfiles_backup/<timestamp>/` before replacing it.

### Options

| Flag | Description |
|------|-------------|
| `--dry-run` | Print what would happen without changing anything |
| `--install-packages` | Also run `apt install` on every package in `packages/apt.txt` |

```bash
./install.sh --dry-run           # preview
./install.sh                     # apply
./install.sh --install-packages  # apply + install packages
```

Override the repo path with the `DOTFILES_DIR` environment variable (default: `$HOME/git/dotfiles`):

```bash
DOTFILES_DIR=/path/to/dotfiles ./install.sh
```

## Suggestions for improvement

- **Add `mopidy` config** (`~/.config/mopidy/mopidy.conf`) with Spotify credentials redacted.
- **Add i3 status bar config** if switching from Polybar back to i3status.
- **Yazi** (`~/.config/yazi/`) is referenced in `.zshrc` (`Ctrl+Y` binding) but no config was found — consider adding a yazi config if customized.
- **Flameshot** has no config file stored (uses defaults); add `~/.config/flameshot/flameshot.ini` if you ever customize it.
- **`~/.profile`** is the system default; not included since it adds no customization.
- **`~/.bashrc`** is the system default with no custom additions; not included.
