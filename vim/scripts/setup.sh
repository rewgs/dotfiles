#!/bin/bash
#
# Symlinks config/vimrc to ~/.vimrc.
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
    src="$(dirname "$(dirname "$(realpath "${BASH_SOURCE[0]}")")")/config/vimrc"
    dst="${HOME}/.vimrc"

    if [[ -L "${dst}" ]]; then
        run rm "${dst}"
    elif [[ -e "${dst}" ]]; then
        echo "${dst} is in the way and isn't a symlink. Move it, then re-run." >&2
        exit 1
    fi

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
