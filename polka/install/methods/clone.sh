# shellcheck shell=bash
# Install method: clone polka into $POLKA_SRC (default ~/src/polka), check out the wanted
# commit, and build it. Refuses to touch a checkout with uncommitted changes.

method_check() {
    local ok=0 tool
    for tool in git go make; do
        command -v "${tool}" > /dev/null 2>&1 || { echo "  needs ${tool}, which isn't installed"; ok=1; }
    done
    if [[ -d "${POLKA_SRC}" && -n "$(git -C "${POLKA_SRC}" status --porcelain 2>/dev/null)" ]]; then
        echo "  ${POLKA_SRC} has uncommitted changes; not touching it (set POLKA_SRC to use another checkout)"
        ok=1
    fi
    return "${ok}"
}

method_install() {
    local commit="$1"
    if [[ -d "${POLKA_SRC}/.git" ]]; then
        run git -C "${POLKA_SRC}" fetch --quiet origin
    else
        run mkdir -p "$(dirname "${POLKA_SRC}")"
        run git clone --quiet "${POLKA_REPO}" "${POLKA_SRC}"
    fi
    run git -C "${POLKA_SRC}" checkout --quiet --detach "${commit}"
    run make -C "${POLKA_SRC}" install BINDIR="${POLKA_BINDIR}" DESKTOP=0
}
