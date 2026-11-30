#!/bin/bash
#
# Sets up polka:
# 1. Symlinks config/ (polka's config) to ~/.config/polka (or $XDG_CONFIG_HOME/polka).
# 2. Makes sure polka itself is installed, at the version these dotfiles pin; see
#    install/install.sh for how, and its options (--method, --ref, --reinstall, --check), which
#    this passes along.
#
# Options:
#   -n, --dry-run   show what will happen and not actually execute.
#   --no-install    only link the config.

run() {
    if $DRY_RUN; then
        echo "[dry-run] $*"
    else
        "$@"
    fi
}

main() {
    local src dst
    src="$(dirname "$(dirname "$(realpath "${BASH_SOURCE[0]}")")")/config"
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
INSTALL=true
INSTALL_ARGS=()

while [[ $# -gt 0 ]]; do
    case "$1" in
    -n | --dry-run) DRY_RUN=true; INSTALL_ARGS+=("$1") ;;
    --no-install) INSTALL=false ;;
    --method | --ref) INSTALL_ARGS+=("$1" "$2"); shift ;;
    *) INSTALL_ARGS+=("$1") ;;
    esac
    shift
done

$DRY_RUN && echo "NOTE: This is a dry-run. No changes will be made."

main

if $INSTALL; then
    "$(dirname "$(realpath "${BASH_SOURCE[0]}")")/install/install.sh" ${INSTALL_ARGS[@]+"${INSTALL_ARGS[@]}"}
fi
