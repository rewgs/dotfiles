#!/bin/bash
#
# Symlinks the config directory for this machine's $HOSTNAME to ~/.config/hypr. (The files shared by
# every machine are reached through its tracked `common` symlink.)

hyprland::symlink() {
    local src dst
    src="$(realpath "$(dirname "${BASH_SOURCE[0]}")/..")/config/$HOSTNAME"
    dst="$HOME/.config/hypr"

    if [[ ! -d "$src" ]]; then
        echo "No config found for hostname '$HOSTNAME' ($src)." >&2
        exit 1
    fi

    if [[ -L "$dst" ]]; then
        rm "$dst"
    elif [[ -e "$dst" ]]; then
        echo "$dst is in the way and isn't a symlink. Move it, then re-run." >&2
        exit 1
    fi

    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
}

hyprland::symlink
