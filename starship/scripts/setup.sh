#!/bin/bash
#
# Symlinks `starship.toml` to ~/.config/starship.toml

setup::main() {
    local src
    local name
    local dst_dir
    local dst

    src="$(realpath "$(dirname "${BASH_SOURCE}")"/../config/starship.toml)"
    name="$(basename "$src")"

    dst_dir="${HOME}/.config"
    dst="${dst_dir}/${name}"

    if [[ ! -d "$dst_dir" ]]; then 
        mkdir -p "$dst_dir"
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
setup::main
