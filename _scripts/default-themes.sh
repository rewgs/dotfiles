#!/bin/bash
#
# Makes the default theme (onedark) files for the apps whose configs need a file to be there: fuzzel,
# waybar, and wayle (their theme layers; wayle drops every import if one is missing) and btop (its
# "current" theme). Other apps' configs load the default by themselves.
#
# Only makes what's missing, so it never changes a theme that's been set (e.g. by polka). The files
# it makes are gitignored. Run by those apps' setup scripts; safe to run any time.
#
# Run with -n/--dry-run flag to show what will happen and not actually execute.

set -eu

DRY_RUN=false
case "${1:-}" in
-n | --dry-run) DRY_RUN=true ;;
esac

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
THEME=onedark

run() {
    if $DRY_RUN; then echo "[dry-run] $*"; else "$@"; fi
}

# Makes $1 a symlink to $2, or to an empty file if $2 doesn't exist.
layer() {
    local dst="$1" src="$2"
    [[ -e "${dst}" ]] && return 0
    [[ -e "${src}" ]] || src="${DOTFILES}/_scripts/empty-theme"
    run mkdir -p "$(dirname "${dst}")"
    run ln -sfn "${src}" "${dst}" # -f replaces a dangling link
}

# Makes the layers (files ending in $2) of app $1, whose themes are in config/$4, for every host whose
# config file $3 uses them.
layers() {
    local app="$1" ext="$2" file="$3" host config themes
    config="${DOTFILES}/${app}/config"
    themes="${config}/$4"
    for host in "${config}"/*/; do
        host="${host%/}"
        grep -qs current-theme/base "${host}/${file}" || continue
        layer "${host}/current-theme/base.${ext}" "${themes}/${THEME}.${ext}"
        layer "${host}/current-theme/common.${ext}" "${themes}/overrides/${THEME}.${ext}"
        layer "${host}/current-theme/host.${ext}" "${host}/themes/overrides/${THEME}.${ext}"
    done
}

layers fuzzel ini fuzzel.ini common/themes
layers waybar css style.css common/themes
layers wayle toml config.toml themes

btop="${DOTFILES}/btop/config/themes"
if [[ ! -e "${btop}/current.theme" ]]; then
    run cp "${btop}/${THEME}.theme" "${btop}/current.theme"
fi
