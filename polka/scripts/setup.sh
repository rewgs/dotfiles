#!/bin/bash
#
# Sets up polka:
# 1. Symlinks config/polka.json (polka's config) to ~/.config/polka.json (or $XDG_CONFIG_HOME/polka.json).
# 2. Makes sure polka itself is installed, from the latest commit on its main
#    branch; see install/install.sh for how, and its options (--method, --ref, --reinstall, --check), which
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
    local root src dst config_home old
    config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
    root="$(dirname "$(dirname "$(realpath "${BASH_SOURCE[0]}")")")"
    src="${root}/config/polka.json"
    dst="${config_home}/polka.json"

    if [[ -L "${dst}" ]] || [[ -f "${dst}" ]]; then
        run rm "${dst}"
    elif [[ -d "${dst}" ]]; then
        echo "${dst} is a directory. Move it out of the way and re-run."
        exit 1
    fi

    run mkdir -p "$(dirname "${dst}")"
    run ln -s "${src}" "${dst}"

    # Polka's config used to be a directory linked to ~/.config/polka. Remove that link if it's ours.
    old="${config_home}/polka"
    case "$(readlink "${old}" 2>/dev/null)" in
    "${root}/dots" | "${root}/config") run rm "${old}" ;;
    esac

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
