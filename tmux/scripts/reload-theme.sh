#!/bin/sh
#
# Makes a running tmux pick up the theme `polka theme` just chose (see ../dot.json).
#
# A theme plugin only sets the options it styles, so the theme switched away from would leave
# the rest behind (onedark dims inactive panes; gruvbox doesn't undo it). So every global
# option goes back to what a freshly started tmux has, and then the whole config is read again:
# the same result as a fresh start. A fresh server's values, not tmux's built-in defaults: tmux
# sets some at startup, e.g. default-shell from $SHELL (the built-in default is /bin/sh).
# User options (@...) are kept, since plugins keep state in them.

tmux ls >/dev/null 2>&1 || exit 0

# Install the theme's plugin, if it's new: TPM reads the plugin list from the config files.
tpm=$(tmux show-environment -g TMUX_PLUGIN_MANAGER_PATH 2>/dev/null | cut -d= -f2-)
[ -x "${tpm}tpm/bin/install_plugins" ] && "${tpm}tpm/bin/install_plugins" >/dev/null

# A fresh server's global options, as commands that set them. Options shown without a value
# (empty lists, like pane-colours) are left unset.
fresh=$(mktemp)
trap 'rm -f "$fresh"' EXIT
socket="polka-fresh-$$"
tmux -L "$socket" -f /dev/null new-session -d
{
	tmux -L "$socket" show-options -g | awk '!/^@/ && NF > 1 { print "set-option -g " $0 }'
	tmux -L "$socket" show-options -gw | awk '!/^@/ && NF > 1 { print "set-option -gw " $0 }'
} > "$fresh"
tmux -L "$socket" kill-server

unset_all() { # $1: -g or -gw
	tmux show-options "$1" | awk '{ sub(/\[.*/, "", $1); if ($1 !~ /^@/) print $1 }' | sort -u |
		while read -r option; do tmux set-option "$1"u "$option"; done
}
unset_all -g
unset_all -gw
tmux source-file "$fresh"

tmux source-file ~/.config/tmux/tmux.conf
