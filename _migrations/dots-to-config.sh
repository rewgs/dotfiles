#!/bin/bash
#
# Run once per machine, right after checking out the commit that renamed every dot's `dots`
# directory to `config`. Safe to re-run.
#
# 1. Moves what git left behind in the old directories (ignored files, e.g. weechat's sec.conf).
#    Never overwrites anything: files that exist on both sides are reported and left alone.
# 2. Repoints symlinks (in $HOME, ~/.config, polka's state, and this repo) from dots to config.
#
# Run with -n/--dry-run flag to show what will happen and not actually execute.

set -u

DRY_RUN=false
case "${1:-}" in
-n | --dry-run) DRY_RUN=true ;;
esac

run() {
    if $DRY_RUN; then echo "[dry-run] $*"; else "$@"; fi
}

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
problems=0
warn() { echo "WARNING: $*" >&2; problems=$((problems + 1)); }

move_leftovers() {
    local old new src dst
    while IFS= read -r -d '' old; do
        new="${old%/dots}/config"
        if [[ ! -d "$new" ]]; then
            warn "$old has no matching config directory; skipped"
            continue
        fi
        while IFS= read -r -d '' src; do
            if [[ "${src##*/}" == .git ]]; then
                warn "${src%/.git} is an old submodule checkout; delete it by hand, then run: git submodule update --init"
                continue
            fi
            dst="$new/${src#"$old"/}"
            if [[ -e "$dst" || -L "$dst" ]]; then
                warn "not overwriting $dst; left $src"
                continue
            fi
            run mkdir -p "$(dirname "$dst")"
            run mv "$src" "$dst"
        done < <(find "$old" \( -type d -exec test -e '{}/.git' \; -exec printf '%s/.git\0' '{}' \; -prune \) -o \( \( -type f -o -type l \) -print0 \))
        $DRY_RUN || find "$old" -depth -type d -empty -exec rmdir '{}' \;
    done < <(find "$DOTFILES" \( -name .git -o -path "$DOTFILES/polka/src" \) -prune -o -type d -name dots -print0 -prune)
}

relink() {
    local link="$1" target rest new
    target="$(readlink "$link")"
    case "$target" in
    "$DOTFILES"/*) rest="${target#"$DOTFILES"}" ;;
    *) return ;;
    esac
    case "$rest/" in
    /polka/dots/) return ;; # replaced by ~/.config/polka.json; see polka/scripts/setup.sh
    */dots/*) ;;
    *) return ;;
    esac
    rest="$rest/"
    new="$DOTFILES${rest%%/dots/*}/config/${rest#*/dots/}"
    new="${new%/}"
    if [[ ! -e "$new" ]] && ! $DRY_RUN; then
        warn "$link points at $target, which has no counterpart at $new; left alone"
        return
    fi
    run rm "$link"
    run ln -s "$new" "$link"
}

relink_under() {
    local dir="$1" depth="$2" link
    [[ -d "$dir" ]] || return 0
    while IFS= read -r -d '' link; do
        relink "$link"
    done < <(find "$dir" -maxdepth "$depth" -name .git -prune -o -type l -print0 2>/dev/null)
}

move_leftovers
relink_under "$DOTFILES" 20
relink_under "$HOME" 1
relink_under "$CONFIG" 4
relink_under "$HOME/.local/state/polka" 4
relink_under "$HOME/Library/Application Support" 2
relink_under "$HOME/Documents" 2

# Some configs need theme files to be there.
$DRY_RUN || "$DOTFILES/_scripts/default-themes.sh"

if [[ $problems -gt 0 ]]; then
    echo "Done, with $problems warning(s) above."
    exit 1
fi
echo "Done."
