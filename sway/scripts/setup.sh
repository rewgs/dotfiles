#!/bin/bash
#
# Symlinks sway dotfiles as necessary to `~/.config/sway`.
# Each directory is the hostname of a machine; a machine with that hostname uses those files.


main() {
    local _THIS_DIR="$(realpath "$(dirname "$BASH_SOURCE")/..")"
    local SRC="$_THIS_DIR/config"
    local DST="$HOME/.config/sway"
    local DST_DIR="$(realpath $(dirname "$DST"))"

    if [[ ! -d "$DST_DIR" ]]; then mkdir -p "$DST_DIR"; fi

    # The final ~/.config/sway needs to be a symlink. 
    if [[ -L "$DST" ]]; then
        rm "$DST"
    elif [[ -e "$DST" ]]; then
        echo "$DST is in the way and isn't a symlink. Move it, then re-run." >&2
        exit 1
    fi

    if [[ ! -L "$DST" ]]; then ln -s "$SRC" "$DST"; fi
}
main
