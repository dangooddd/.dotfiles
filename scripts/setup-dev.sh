#!/usr/bin/env bash

cd "$(dirname "$0")/.."
home/.local/bin/apply
export PATH="${HOME}/.pixi/bin:${HOME}/.local/bin:${PATH}"

if ! command -v pixi &> /dev/null; then
    curl -fsSL https://pixi.sh/install.sh | PIXI_NO_PATH_UPDATE=1 bash
fi

pixi global install \
    uv ty ruff fzf tmux nvim lazygit btop nodejs \
    imagemagick ripgrep opencode tree-sitter-cli
