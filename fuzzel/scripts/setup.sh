#!/bin/bash
#
# Finds the subdirectory in config that matches the current machine's $HOSTNAME; if not found, prompts the user which machine's config to use, with an option to copy it and create a new config for the current machine. Symlinks the (sub)directory containing fuzzel.ini to ~/.config/fuzzel.
#
# Run with -n/--dry-run flag to show what will happen and not actually execute.

run() {
    if $DRY_RUN; then
        echo "[dry-run] $*"
    else
        "$@"
    fi
}

# Tab-completion handler used by bind -x during config selection.
# Reads from the global _FUZZEL_CONFIGS array.
_fuzzel_tab_complete() {
    local -a matches
    mapfile -t matches < <(compgen -W "${_FUZZEL_CONFIGS[*]}" -- "${READLINE_LINE}")
    if [[ ${#matches[@]} -eq 1 ]]; then
        READLINE_LINE="${matches[0]}"
        READLINE_POINT=${#READLINE_LINE}
    elif [[ ${#matches[@]} -gt 1 ]]; then
        echo
        printf '  %s\n' "${matches[@]}"
        echo -n "Which config to use as a base? ${READLINE_LINE}"
    fi
}

main() {
    local dots_dir
    dots_dir="$(dirname "$(dirname "$(realpath "${BASH_SOURCE[0]}")")")/config"

    local host_dir="${dots_dir}/${HOSTNAME}"

    if [[ ! -d "${host_dir}" ]]; then
        echo "No config found for hostname '${HOSTNAME}'."
        echo "Available configs:"
        for dir in "${dots_dir}"/*/; do
            echo "  $(basename "${dir}")"
        done
        echo

        # Populate global for _fuzzel_tab_complete, then bind tab to it.
        _FUZZEL_CONFIGS=()
        for dir in "${dots_dir}"/*/; do
            _FUZZEL_CONFIGS+=("$(basename "${dir}")")
        done
        bind -x '"\t":_fuzzel_tab_complete' 2>/dev/null

        local chosen
        read -re -p "Which config to use as a base? " chosen

        bind '"\t":complete' 2>/dev/null
        unset _FUZZEL_CONFIGS

        if [[ ! -d "${dots_dir}/${chosen}" ]]; then
            echo "Invalid choice '${chosen}'. Exiting."
            exit 1
        fi

        local action
        while true; do
            read -rp "Use '${chosen}' as-is, or copy it to create a new config for '${HOSTNAME}'? [use/copy] " action
            case "${action}" in
                use)  break ;;
                copy) break ;;
                *)    echo "Please enter 'use' or 'copy'." ;;
            esac
        done

        if [[ "${action}" == "copy" ]]; then
            echo "Copying '${chosen}' config to '${HOSTNAME}'..."
            run cp -r "${dots_dir}/${chosen}" "${host_dir}"
        else
            host_dir="${dots_dir}/${chosen}"
        fi
    fi

    local src="${host_dir}"

    local dst="${HOME}/.config/fuzzel"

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

# The config needs theme files to be there.
default_themes="$(dirname "$(dirname "$(dirname "$(realpath "${BASH_SOURCE[0]}")")")")/_scripts/default-themes.sh"
if $DRY_RUN; then "${default_themes}" --dry-run; else "${default_themes}"; fi
