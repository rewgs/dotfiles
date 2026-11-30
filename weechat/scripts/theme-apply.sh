#!/bin/sh
#
# Applies a WeeChat theme (config/themes/<name>.theme) with WeeChat's own
# `/theme apply`, then saves. Run by `polka theme` as this dot's theme reload
# command (see dot.json), after it builds config/themes/current.theme.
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

# WeeChat needs a UTF-8 locale to save its config intact: without one (e.g. when polka runs
# from an app launcher with a bare environment), characters like the "│" in
# weechat.look.prefix_suffix get saved as "?".
utf8_locale() {
    case "${LC_ALL:-${LC_CTYPE:-${LANG:-}}}" in
    *[Uu][Tt][Ff]-8* | *[Uu][Tt][Ff]8*) return 0 ;;
    *) return 1 ;;
    esac
}

if ! $sent && command -v weechat-headless > /dev/null 2>&1; then
    if utf8_locale; then
        weechat-headless -a --dir "$config_dir" -r "/theme apply $name;/save;/quit" > /dev/null 2>&1
    else
        LC_ALL=C.UTF-8 weechat-headless -a --dir "$config_dir" -r "/theme apply $name;/save;/quit" > /dev/null 2>&1
    fi
fi
