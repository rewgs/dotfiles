#!/bin/sh
#
# Applies the theme `polka theme` chose (see ../dot.json): a theme from kitty's own collection,
# written where kitty.conf includes it after its default. Then running kittys reload.
#
# Not `kitten themes "<name>"`: that also edits kitty.conf, which is in the dotfiles.
set -e

dir="$POLKA_STATE_DIR/theme/kitty"
mkdir -p "$dir"
kitten themes --dump-theme "$POLKA_THEME_VALUE" > "$dir/.theme.conf.tmp"
mv "$dir/.theme.conf.tmp" "$dir/theme.conf"

if [ -z "$POLKA_NO_RELOAD" ]; then
	pkill -USR1 -x kitty || true
fi
