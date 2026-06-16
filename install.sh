#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/git/dotfiles}"
BACKUP_DIR="$HOME/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"

DRY_RUN=false
INSTALL_PACKAGES=false

log() {
  printf "\033[1;32m[INFO]\033[0m %s\n" "$1"
}

warn() {
  printf "\033[1;33m[WARN]\033[0m %s\n" "$1"
}

err() {
  printf "\033[1;31m[ERROR]\033[0m %s\n" "$1"
}

usage() {
  cat <<EOF
Usage: ./install.sh [options]

Options:
  --dry-run           Show what would be done, without changing anything
  --install-packages  Install packages listed in packages/apt.txt
  -h, --help          Show this help message

Environment:
  DOTFILES_DIR        Path to dotfiles repository. Default: \$HOME/git/dotfiles
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --install-packages)
      INSTALL_PACKAGES=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      err "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

run() {
  if [[ "$DRY_RUN" == true ]]; then
    echo "[DRY-RUN] $*"
  else
    "$@"
  fi
}

ensure_dir() {
  local dir="$1"

  if [[ ! -d "$dir" ]]; then
    log "Creating directory: $dir"
    run mkdir -p "$dir"
  fi
}

backup_path() {
  local path="$1"

  ensure_dir "$BACKUP_DIR"

  local relative_path="${path#"$HOME"/}"
  local backup_target="$BACKUP_DIR/$relative_path"

  ensure_dir "$(dirname "$backup_target")"

  log "Backing up existing path: $path -> $backup_target"
  run mv "$path" "$backup_target"
}

link_file() {
  local source="$1"
  local target="$2"

  if [[ ! -e "$source" ]]; then
    warn "Source does not exist, skipping: $source"
    return
  fi

  ensure_dir "$(dirname "$target")"

  if [[ -L "$target" ]]; then
    local current_target
    current_target="$(readlink "$target")"

    if [[ "$current_target" == "$source" ]]; then
      log "Already linked: $target -> $source"
      return
    fi

    warn "Existing symlink points elsewhere: $target -> $current_target"
    backup_path "$target"
  elif [[ -e "$target" ]]; then
    warn "Existing file/directory found: $target"
    backup_path "$target"
  fi

  log "Linking: $target -> $source"
  run ln -s "$source" "$target"
}

setup_ppas() {
  if [[ "$INSTALL_PACKAGES" != true ]]; then
    return
  fi

  log "Adding required PPAs"
  run sudo add-apt-repository -y ppa:aslatter/ppa        # alacritty
  run sudo add-apt-repository -y ppa:neovim-ppa/unstable # neovim
}

install_packages() {
  local apt_file="$DOTFILES_DIR/packages/apt.txt"

  if [[ "$INSTALL_PACKAGES" != true ]]; then
    return
  fi

  if [[ ! -f "$apt_file" ]]; then
    warn "APT package list not found: $apt_file"
    return
  fi

  log "Installing APT packages from: $apt_file"
  run sudo apt update

  mapfile -t packages < <(grep -vE '^\s*#|^\s*$' "$apt_file")

  if [[ "${#packages[@]}" -eq 0 ]]; then
    warn "No packages found in $apt_file"
    return
  fi

  run sudo apt install -y "${packages[@]}"
}

refresh_font_cache() {
  log "Refreshing font cache"
  run fc-cache -fv
}

post_install_notes() {
  cat <<EOF

Next steps:

1. Reload i3:
   i3-msg restart

2. Restart Polybar:
   killall polybar
   ~/.config/polybar/launch.sh

3. If using autorandr, check detected profiles:
   autorandr

4. Start Neovim and sync plugins:
   nvim
   :Lazy sync
   :Mason

Backups (if any) were created at:
  $BACKUP_DIR

EOF
}

main() {
  log "Using dotfiles directory: $DOTFILES_DIR"

  if [[ ! -d "$DOTFILES_DIR" ]]; then
    err "Dotfiles directory does not exist: $DOTFILES_DIR"
    exit 1
  fi

  setup_ppas
  install_packages

  log "Creating user config directories"
  ensure_dir "$HOME/.config"
  ensure_dir "$HOME/.local/bin"
  ensure_dir "$HOME/.local/share/fonts"

  log "Linking WM and bar configs"
  link_file "$DOTFILES_DIR/.config/i3"       "$HOME/.config/i3"
  link_file "$DOTFILES_DIR/.config/polybar"  "$HOME/.config/polybar"
  link_file "$DOTFILES_DIR/.config/rofi"     "$HOME/.config/rofi"

  log "Linking terminal and editor configs"
  link_file "$DOTFILES_DIR/.config/alacritty" "$HOME/.config/alacritty"
  link_file "$DOTFILES_DIR/.config/nvim"      "$HOME/.config/nvim"

  log "Linking display and monitor configs"
  link_file "$DOTFILES_DIR/.config/autorandr" "$HOME/.config/autorandr"

  log "Linking shell configs"
  link_file "$DOTFILES_DIR/.zshrc"    "$HOME/.zshrc"
  link_file "$DOTFILES_DIR/.p10k.zsh" "$HOME/.p10k.zsh"

  log "Linking GTK configs"
  # Link settings.ini individually — GTK writes bookmarks to this directory
  ensure_dir "$HOME/.config/gtk-3.0"
  link_file "$DOTFILES_DIR/.gtkrc-2.0"                    "$HOME/.gtkrc-2.0"
  link_file "$DOTFILES_DIR/.config/gtk-3.0/settings.ini"  "$HOME/.config/gtk-3.0/settings.ini"

  log "Linking git config"
  # Link ignore individually — ~/.config/git/config may contain machine-specific settings
  ensure_dir "$HOME/.config/git"
  link_file "$DOTFILES_DIR/.config/git/ignore" "$HOME/.config/git/ignore"

  log "Linking utility configs"
  link_file "$DOTFILES_DIR/.config/btop"          "$HOME/.config/btop"
  link_file "$DOTFILES_DIR/.config/neofetch"      "$HOME/.config/neofetch"
  link_file "$DOTFILES_DIR/.config/tmux.conf"     "$HOME/.config/tmux.conf"
  link_file "$DOTFILES_DIR/.yarnrc"               "$HOME/.yarnrc"

  refresh_font_cache

  post_install_notes
}

main "$@"
