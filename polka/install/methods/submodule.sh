# shellcheck shell=bash
# Install method: build polka from the polka/src submodule of these dotfiles.
#
# The submodule is checked out at the pinned commit, so pulling these dotfiles (and running
# setup) always builds the polka they were written for. Bump the pin by committing a new
# submodule commit: `git -C polka/src checkout <commit> && git add polka/src`.

method_check() {
    local ok=0 tool
    for tool in git go make; do
        command -v "${tool}" > /dev/null 2>&1 || { echo "  needs ${tool}, which isn't installed"; ok=1; }
    done
    return "${ok}"
}

method_install() {
    local commit="$1" src="${DOTFILES}/${SUBMODULE}"
    run git -C "${DOTFILES}" submodule update --init "${SUBMODULE}"
    if [[ "${commit}" != "$(pinned_commit)" ]]; then
        log "note: checking out ${commit:0:12} in ${SUBMODULE}, which isn't the pinned commit;"
        log "      git will show the submodule as changed until you commit or reset it."
        run git -C "${src}" fetch --quiet origin
        run git -C "${src}" checkout --quiet --detach "${commit}"
    fi
    run make -C "${src}" install BINDIR="${POLKA_BINDIR}" DESKTOP=0
}
