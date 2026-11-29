#!/bin/bash
#
# Sets up polka's config: symlinks dots/ to ~/.config/polka (or $XDG_CONFIG_HOME/polka).
#
# Run with -n/--dry-run flag to show what will happen and not actually execute.

run() {
    if $DRY_RUN; then
        echo "[dry-run] $*"
    else
        "$@"
    fi
}

main() {
    local src dst
    src="$(dirname "$(realpath "${BASH_SOURCE[0]}")")/dots"
    dst="${XDG_CONFIG_HOME:-$HOME/.config}/polka"

    if [[ -L "${dst}" ]] || [[ -f "${dst}" ]]; then
        run rm "${dst}"
    elif [[ -d "${dst}" ]]; then
        echo "${dst} is a real directory, not a symlink. Move it out of the way and re-run."
        exit 1
    fi

    run mkdir -p "$(dirname "${dst}")"
    run ln -s "${src}" "${dst}"

    if ! $DRY_RUN; then
        echo "Symlinked:"
        echo -e "\t${src}"
        echo -e "\tto"
        echo -e "\t${dst}"
    fi
}

DRY_RUN=false

while [[ "$1" == -* ]]; do
    case "$1" in
    -n | --dry-run) DRY_RUN=true ;;
    esac
    shift
done

$DRY_RUN && echo "NOTE: This is a dry-run. No changes will be made."

main
