#!/bin/bash
#
# Symlinks config dir to ~/.config/poem

src="$(realpath $(dirname $BASH_SOURCE)/../config)"
dst="$HOME/.config/poem"

if [[ -L "$dst" ]]; then
    rm "$dst"
elif [[ -e "$dst" ]]; then
    echo "$dst is in the way and isn't a symlink. Move it, then re-run." >&2
    exit 1
fi

if [[ ! -d "$dst" ]] || [[ ! -L "$dst" ]]; then
    echo "Symlinks $src to $dst"
    ln -s "$src" "$dst"
fi
