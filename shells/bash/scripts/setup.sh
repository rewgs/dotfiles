#!/bin/bash
#
# Symlinks the files in config dir to $HOME.
# Run with -n/--dry-run flag to show what will happen and not actually execute.

run() {
    if $DRY_RUN; then
        echo "[dry-run] $*"
    else
        "$@"
    fi
}

main() {
    for file in "$(dirname "$(dirname "$(realpath "${BASH_SOURCE[0]}")")")/config"/*; do
        local src
        local dst

        src="$(realpath "${file}")"
        dst="${HOME}/.$(basename "${src}")"

        if [[ -L "${dst}" ]]; then
            run rm "${dst}"
        elif [[ -e "${dst}" ]]; then
            echo "${dst} is in the way and isn't a symlink. Move it, then re-run." >&2
            exit 1
        fi

        if $DRY_RUN || [[ ! -L "${dst}" ]]; then
            run ln -s "${src}" "${dst}"
            if ! $DRY_RUN; then
                echo "Symlinked:"
                echo -e "\t${src}"
                echo -e "\tto"
                echo -e "\t${dst}\n"
            fi
        fi
    done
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
