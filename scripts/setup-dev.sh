#!/usr/bin/env bash

cd "$(dirname "$0")/.."
home/.local/bin/apply
export PATH="$HOME/.local/bin:$PATH"

if ! command -v mise &> /dev/null; then
    curl -fsSL https://mise.run | sh
fi

mise use -g \
    uv ty ruff fzf tmux neovim lazygit \
    btop opencode tree-sitter
