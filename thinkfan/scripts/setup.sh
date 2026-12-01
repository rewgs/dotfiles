#!/bin/bash
#
# Symlinks thinkfan config file.

setup::main() {
    local SRC="$(realpath "$(dirname "$BASH_SOURCE")/..")/thinkfan.yaml"
    local DST="/etc/thinkfan.yaml"

    if [[ ! -d "$(dirname $DST)" ]]; then 
        mkdir "$(dirname $DST)"
    fi

    if [[ -L "$DST" ]]; then
        sudo rm "$DST"
    elif [[ -e "$DST" ]]; then
        echo "$DST is in the way and isn't a symlink. Move it, then re-run." >&2
        exit 1
    fi

    if [[ ! -L "$DST" ]]; then
        sudo ln -s "$SRC" "$DST"
    fi
}
setup::main
