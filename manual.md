# Manual Installation Guide

This document lists software, assets, and configurations that require manual installation or additional setup after installing the system packages.

---

# Fonts

## JetBrainsMono Nerd Font

Required by:

* Alacritty
* Polybar
* Rofi
* Neovim

Installation:

* Download the latest Nerd Font release.
* Install the `JetBrainsMono Nerd Font` family.
* Refresh the font cache:

```bash
fc-cache -fv
```

---

# GTK Theme

## Gruvbox GTK Theme

Repository:

* https://github.com/Fausto-Korpsvart/Gruvbox-GTK-Theme

Installation:

* Clone the repository.
* Install the desired variant using the provided installation script.
* Apply the theme using `lxappearance`.

---

# Icon Theme

(Optional)

Recommended:

* Papirus Icon Theme

---

# Oh My Zsh

Repository:

https://github.com/ohmyzsh/ohmyzsh

Install using the official installer.

After installation:

* Restore `.zshrc`
* Restore custom aliases
* Restore custom functions

Recommended plugins:

* zsh-autosuggestions
* zsh-syntax-highlighting

---

# Neovim

## Plugin Manager

* lazy.nvim

Repository:

https://github.com/folke/lazy.nvim

Plugins are installed automatically on first launch.

---

# Language Servers

Install using Mason:

* lua-language-server
* pyright
* bash-language-server

Additional language servers may be installed depending on future development needs.

---

# Gruvbox Theme

The following applications should use the Gruvbox color palette:

* Alacritty
* Polybar
* Rofi
* Neovim
* GTK applications

---

# Autorandr Profiles

The following monitor layouts should be recreated after installation:

* Home (external monitor on the right)
* Home Vertical (external monitor above laptop)
* Office

Each profile should be saved using:

```bash
autorandr --save <profile-name>
```

---

# Custom Scripts

The following scripts should be restored if present:

* Polybar launch script
* xrandr monitor layout scripts
* Touchpad configuration scripts
* Utility scripts
* Personal shell scripts

---

# GTK Configuration

Restore:

* GTK theme
* Icon theme
* Cursor theme
* Font settings

Prefer configuring these through `lxappearance`.

---

# Applications Requiring Manual Configuration

The following applications should be reviewed after installation:

## Polybar

* Verify monitor detection
* Verify fonts
* Verify workspace module
* Verify audio/calendar modules

## Rofi

* Restore custom theme
* Restore keybindings

## Alacritty

* Restore Gruvbox colors
* Restore fonts
* Restore shell configuration

## Neovim

* Run `:Lazy sync`
* Run `:Mason`
* Install required language servers
* Verify Treesitter parsers

## Flameshot

Restore:

* Screenshot keybindings
* Save location
* UI preferences

## Yazi

Restore:

* Keybindings
* Theme
* Integration with Neovim

---

# Notes

This repository intentionally excludes:

* caches
* logs
* temporary files
* compiled artifacts
* downloaded plugins
* generated files
* package manager caches

Everything listed above must be recreated manually or by running the appropriate installation commands after cloning the repository.

