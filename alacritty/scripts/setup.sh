#!/bin/bash
#
# Symlinks the `config` dir to `~/.config/alacritty`.
# NOTE: This will silently delete `~/.config/alacritty` (whether it is a directory or symlink)!

function main {
    local src="$(realpath "$(dirname "${BASH_SOURCE}")/../config")"
    local dst="$HOME/.config/alacritty"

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
