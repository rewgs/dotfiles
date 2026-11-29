#!/bin/sh
#
# Applies a WeeChat theme (dots/themes/<name>.theme) with WeeChat's own
# `/theme apply`, then saves. Run by `polka theme` as this dot's theme reload
# command (see dot.json), after it builds dots/themes/current.theme.
#
# - Running WeeChats get the commands through their FIFO (fifo plugin).
# - If none is running, a headless WeeChat applies the theme, saves, and quits
#   (with -a, so it doesn't connect to any servers).

set -eu

name="${1:-current}"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/weechat"
fifo_dir="${XDG_RUNTIME_DIR:-/tmp}/weechat"

sent=false
for fifo in "$fifo_dir"/weechat_fifo_*; do
    [ -p "$fifo" ] || continue
    printf '*/theme apply %s\n*/save\n' "$name" > "$fifo"
    sent=true
done

if ! $sent && command -v weechat-headless > /dev/null 2>&1; then
    weechat-headless -a --dir "$config_dir" -r "/theme apply $name;/save;/quit" > /dev/null 2>&1
fi
