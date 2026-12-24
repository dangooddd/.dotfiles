#!/usr/bin/env bash

cd "$(dirname "$0")/.."
home/.local/bin/apply

if ! command -v yay &> /dev/null; then
    sudo pacman -S --noconfirm --needed git base-devel
    build="$(mktemp -d)"
    git clone https://aur.archlinux.org/yay.git "$build"
    (cd "$build" && makepkg -si --noconfirm)
    rm -rf "$build"
fi

yay -S --needed --noconfirm \
    ttc-iosevka ttc-iosevka-aile ttc-iosevka-etoile \
    pixi uv ty ruff fzf tmux neovim lazygit btop opencode \
    ripgrep bash-completion pandoc-cli tree-sitter-cli \
    ghostty flatpak wl-clipboard

flatpak install -y \
    com.obsproject.Studio \
    com.github.flxzt.rnote \
    net.davidotek.pupgui2 \
    com.valvesoftware.Steam
