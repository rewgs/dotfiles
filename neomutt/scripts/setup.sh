#!/bin/bash
#
# Sets up neomutt dotfiles.

neomutt-setup::main() {
    local src="$(realpath "$(dirname "${BASH_SOURCE}")/..")/config"
    local dst="$HOME/.config/neomutt"

    # echo "src: $src"
    # echo "dst: $dst"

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
neomutt-setup::main
