#!/bin/bash
#
# Checks that the dotfiles work without polka: for each host, runs the setup scripts (twice) in a
# sandbox with an empty $HOME, no network, and no polka, then checks that each app's config loads
# and has the default theme's colors. Apps that aren't installed are skipped. Needs bubblewrap.
#
# Tests the working tree, including uncommitted files. Touches nothing outside the sandbox.
#
# Usage: check-without-polka.sh [host...]   (default: every Linux host with a hypr config)

set -u

DOTS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"

if [[ "${1:-}" != --inside ]]; then
    command -v bwrap >/dev/null || { echo "bubblewrap (bwrap) is needed." >&2; exit 1; }
    hosts=("$@")
    [[ ${#hosts[@]} -gt 0 ]] || for d in "${DOTS}"/hypr/config/rewgs-*/; do hosts+=("$(basename "$d")"); done
    failed=0
    for host in "${hosts[@]}"; do
        echo "== ${host}"
        home="$(mktemp -d)"
        mkdir -p "${home}/dotfiles" "${home}/.local/share/nvim" "${home}/run" "${home}/.tmux/plugins/tpm"
        (cd "${DOTS}" && git ls-files -co --exclude-standard -z | while IFS= read -r -d '' f; do
            if [[ -f "$f" || -L "$f" ]]; then printf '%s\0' "$f"; fi
        done | tar c --null --no-recursion -T - | tar x -C "${home}/dotfiles")
        data=()
        [[ -d "${HOME}/.local/share/nvim" ]] && data=(--overlay-src "${HOME}/.local/share/nvim" --tmp-overlay "${HOME}/.local/share/nvim")
        # An empty /tmp and a cleared environment keep it from reaching running apps.
        timeout 180 bwrap --ro-bind / / --dev /dev --proc /proc --tmpfs /tmp --tmpfs /run \
            --bind "${home}" "${HOME}" "${data[@]}" --unshare-all --hostname "${host}" --die-with-parent \
            --clearenv --setenv PATH /usr/local/bin:/usr/bin:/bin --setenv HOME "${HOME}" --setenv LANG C.UTF-8 \
            --setenv TERM xterm-256color --setenv XDG_RUNTIME_DIR "${HOME}/run" --chdir "${HOME}" \
            bash "${HOME}/dotfiles/_scripts/check-without-polka.sh" --inside </dev/null || failed=1
        rm -rf -- "${home}"
    done
    exit "${failed}"
fi

host="$(uname -n)"
failed=0
ok() { echo "  ok    $*"; }
fail() { echo "  FAIL  $*"; failed=1; }
has() { command -v "$1" >/dev/null || { echo "  skip  $1 (not installed)"; return 1; }; }
# expect NAME WANT GOT: GOT must contain WANT.
expect() { if [[ -n "$2" && "${3,,}" == *"${2,,}"* ]]; then ok "$1"; else fail "$1: wanted $2, got: ${3:-nothing}"; fi; }
# The first value of key $2 in file $1.
value() { grep -m1 -E "^[[:space:]]*$2[ =]" "$1" | grep -oiE '#[0-9a-f]{6}' | head -1; }

command -v polka >/dev/null && fail "polka is on PATH; this isn't testing what it should"

for app in btop fuzzel ghostty hypr kitty nvim tmux waybar wayle weechat wezterm shells/bash shells/sh; do
    script="${DOTS}/${app}/scripts/setup.sh"
    [[ "${app}" == weechat ]] && script="${DOTS}/weechat/scripts/setup.py"
    case "${app}" in wayle | waybar | kitty | ghostty | fuzzel | btop | tmux)
        [[ -d "${DOTS}/${app}/config/${host}" ]] || { echo "  skip  ${app} (no config for this host)"; continue; } ;;
    esac
    for n in 1 2; do
        out="$("${script}" 2>&1)" || { fail "${app} setup, run ${n}: ${out}"; break; }
    done
done

# A real file must survive its setup script.
rm -f ~/.bashrc && echo mine >~/.bashrc
"${DOTS}/shells/bash/scripts/setup.sh" >/dev/null 2>&1
expect "setup leaves real files alone" mine "$(cat ~/.bashrc)"

c=~/.config
if [[ -e $c/kitty ]] && has kitty; then
    kitty +runpy "from kitty.config import load_config; import os
o = load_config(os.path.expanduser('~/.config/kitty/kitty.conf'))
open(os.path.expanduser('~/kitty.out'), 'w').write(o.background.as_sharp)" >/dev/null 2>&1
    expect kitty "$(value "${DOTS}/kitty/config/common/themes/onedark.conf" background)" "$(cat ~/kitty.out 2>/dev/null)"
fi
if [[ -e $c/ghostty ]] && has ghostty; then
    # Not the background: show-config leaves out values that equal ghostty's defaults.
    expect ghostty "$(value "${DOTS}/ghostty/config/common/themes/onedark" foreground)" \
        "$(ghostty +show-config 2>&1 | grep -a '^foreground =')"
fi
if [[ -e $c/fuzzel ]] && has fuzzel; then
    if out="$(fuzzel --check-config 2>&1)"; then ok fuzzel; else fail "fuzzel: ${out}"; fi
    expect "fuzzel layer" onedark "$(readlink $c/fuzzel/current-theme/base.ini)"
fi
if grep -qs current-theme $c/waybar/style.css && has waybar; then
    out="$(python3 - $c/waybar/style.css 2>&1 <<'PY'
import sys, gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk
errors = []
p = Gtk.CssProvider()
p.connect("parsing-error", lambda a, s, e: errors.append(e.message))
try:
    p.load_from_path(sys.argv[1])
except Exception as e:
    errors.append(str(e))
print(errors or "loads")
PY
)"
    expect waybar loads "${out}"
fi
if [[ -e $c/tmux ]] && has tmux; then
    tmux -L check -f ~/.tmux.conf new-session -d 2>/dev/null
    tmux -L check -f /dev/null new-session -d 2>/dev/null
    out="$(tmux -L check show -gv status-style 2>&1)"
    tmux -L check kill-server 2>/dev/null
    tmux -L check2 -f "${DOTS}/tmux/config/common/themes/onedark.conf" new-session -d 2>/dev/null
    want="$(tmux -L check2 show -gv status-style)"
    tmux -L check2 kill-server 2>/dev/null
    expect tmux "${want:-a status-style}" "${out}"
fi
if [[ -e $c/wayle ]] && has wayle; then
    expect wayle "$(value "${DOTS}/wayle/config/themes/overrides/onedark.toml" bg)" "$(wayle config get styling.palette.bg 2>/dev/null | tail -1)"
fi
if [[ -e $c/hypr ]] && has lua; then
    expect hypr "colors" "$(cd $c/hypr && lua -e 'hl = { config = function(t) for _ in pairs(t) do print("colors") end end }
package.path = "./?.lua;" .. package.path; require("common.theme")' 2>&1)"
fi
if has nvim; then
    # The plugins come from this machine, so only what's installed here can be checked.
    expect nvim onedark "$(nvim --headless '+lua vim.defer_fn(function() io.write("colorscheme=" .. tostring(vim.g.colors_name)) vim.cmd("qa!") end, 3000)' 2>&1 | grep -o 'colorscheme=.*')"
fi
if [[ -e $c/wezterm ]] && has lua; then
    # WezTerm can't report its colors, so this runs the theme module with a stand-in for its API.
    expect wezterm "$(value "${DOTS}/wezterm/config/common/themes/onedark.lua" background)" "$(cd $c/wezterm && lua -e '
package.preload.wezterm = function() return {
    home_dir = os.getenv("HOME"), config_dir = os.getenv("HOME") .. "/.config/wezterm",
    hostname = function() return "'"${host}"'" end, log_error = print,
    add_to_config_reload_watch_list = function() end,
} end
package.path = "./?.lua;" .. package.path
local config = {}
require("common.theme").apply_to_config(config)
print(config.colors and config.colors.background)' 2>&1)"
fi
if [[ -e $c/btop ]]; then
    expect btop onedark "$(cmp -s $c/btop/themes/current.theme "${DOTS}/btop/config/themes/onedark.theme" && echo onedark)"
fi
exit "${failed}"
