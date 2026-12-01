#!/bin/bash
#
# Symlinks `config` dir to `~/.config/git`.


main() {
    local src="$(realpath "$(dirname "$BASH_SOURCE")/../config")"
    local dst="$HOME/.config/git"

    if [[ ! -d "$(dirname "$dst")" ]]; then
        mkdir "$(dirname "$dst")"
    fi

    if [[ -L "$dst" ]]; then
        rm "$dst"
    elif [[ -e "$dst" ]]; then
        echo "$dst is in the way and isn't a symlink. Move it, then re-run." >&2
        exit 1
    fi

    if [[ ! -L "$dst" ]]; then
        ln -s "$src" "$dst"
    fi
}
main
