#!/bin/bash
#
# Symlinks $DOTFILES/kanshi/config to ~/.config/kanshi

setup-kanshi::main() {
    local SRC="$(realpath "$(dirname "$BASH_SOURCE")/..")/config"
    local DST="$HOME/.config/kanshi"

    if [[ ! -d "$(dirname "$DST")" ]]; 
        then mkdir -p "$(dirname "$DST")"; 
    fi

    if [[ -L "$DST" ]]; then
        rm "$DST"
    elif [[ -e "$DST" ]]; then
        echo "$DST is in the way and isn't a symlink. Move it, then re-run." >&2
        exit 1
    fi

    if [[ ! -L "$DST" ]]; 
        then ln -s "$SRC" "$DST"; 
    fi
}
setup-kanshi::main
