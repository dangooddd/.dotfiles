#!/usr/bin/env bash

cd "$(dirname "$0")/.."
home/.local/bin/apply
export PATH="/opt/homebrew/bin:$PATH"

if ! command -v brew &> /dev/null; then
    installer="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    NONINTERACTIVE=1 bash -c "$installer"
fi

brew install \
    font-iosevka font-iosevka-aile font-iosevka-etoile \
    git python pixi uv ty ruff btop fzf nvim opencode lazygit \
    ripgrep pandoc tree-sitter-cli bash bash-completion@2 ghostty
