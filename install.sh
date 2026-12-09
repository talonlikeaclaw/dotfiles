#!/usr/bin/env bash
set -e

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS=$(uname)

SHARED=(bat fastfetch git ghostty gitmux helix herdr herdr-app kitty nvim omp opencode pi starship television tmux)

if [[ "$OS" == "Darwin" ]]; then
    PLATFORM=(aerospace karabiner-mac llama-swap-mac little-coder-mac wezterm-mac zed-mac zsh-mac)
elif [[ "$OS" == "Linux" ]]; then
    PLATFORM=(llama-swap niri noctalia wezterm zed zsh)
fi

cd "$DOTFILES"

# Bootstrap git submodules (e.g. TPM)
echo "Initializing submodules..."
git submodule update --init --recursive

for pkg in "${SHARED[@]}" "${PLATFORM[@]}"; do
    if [[ -d "$pkg" ]]; then
        echo "Stowing $pkg..."
        stow -R --target="$HOME" "$pkg"
    fi
done

# The Herdr desktop app ignores symlinked mod folders/files, so mod sources are
# copied instead of stowed.
if [[ -d "$DOTFILES/herdr-app/mod-sources" ]]; then
    echo "Installing Herdr mods..."
    mkdir -p "$HOME/.config/herdr-app/mods"
    cp -R "$DOTFILES/herdr-app/mod-sources/." "$HOME/.config/herdr-app/mods/"
fi

echo "Done."
