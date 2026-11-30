#!/bin/bash
#
# Symlinks zoom `config/zoomus.conf` file to ~/.config/zoomus.conf.

if [[ $(uname) == "Linux" ]]; then
    config="$(realpath "$(dirname "$BASH_SOURCE")/../config")"
    src="$config/zoomus.conf"
    dst="$HOME/.config/zoomus.conf"
    
    # TODO: Check if $dst already exists.
    ln -s "$src" "$dst"
fi
