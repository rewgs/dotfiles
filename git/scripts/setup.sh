#!/bin/bash
#
# Symlinks `config` dir to `~/.config/git`.


main() {
    local src="$(realpath "$(dirname "$BASH_SOURCE")/../config")"
    local dst="$HOME/.config/git"

    if [[ ! -d "$(dirname "$dst")" ]]; then
        mkdir "$(dirname "$dst")"
    fi

    if [[ -d "$dst" ]] || [[ -L "$dst" ]]; then 
        rm -rf "$dst"
    fi

    if [[ ! -L "$dst" ]]; then
        ln -s "$src" "$dst"
    fi
}
main
