#!/usr/bin/env bash
set -e

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS=$(uname)

SHARED=(bat fastfetch git ghostty gitmux helix herdr herdr-app kitty nvim omp opencode pi starship television tmux)

if [[ "$OS" == "Darwin" ]]; then
    PLATFORM=(aerospace karabiner-mac llama-swap-mac little-coder-mac wezterm-mac zed-mac zsh-mac)
elif [[ "$OS" == "Linux" ]]; then
    PLATFORM=(llama-swap niri noctalia umbriel wezterm zed zsh)
fi

cd "$DOTFILES"

# Bootstrap git submodules (e.g. TPM)
echo "Initializing submodules..."
git submodule update --init --recursive

# The Herdr desktop app ignores symlinked mod folders/files, so mod sources are
# copied instead of stowed (herdr-app/.stow-local-ignore keeps them out). This
# runs before stowing so a stow conflict cannot leave the app without its mods.
if [[ -d "$DOTFILES/herdr-app/mod-sources" ]]; then
    echo "Installing Herdr mods..."
    mkdir -p "$HOME/.config/herdr-app/mods"
    cp -R "$DOTFILES/herdr-app/mod-sources/." "$HOME/.config/herdr-app/mods/"
fi

for pkg in "${SHARED[@]}" "${PLATFORM[@]}"; do
    if [[ -d "$pkg" ]]; then
        echo "Stowing $pkg..."
        stow -R --target="$HOME" "$pkg"
    fi
done

echo "Done."
