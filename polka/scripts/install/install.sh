#!/bin/bash
#
# Makes sure polka is installed, at the version these dotfiles pin.
#
# The pin is the commit the polka/src submodule points at (even when the submodule isn't
# checked out). Every install method installs that commit unless --ref says otherwise.
#
# What it does:
#   - polka not found: install it.
#   - polka found, built from the pinned commit: nothing.
#   - polka found, built from another commit (or unknown): report it and leave it alone, so a
#     polka you built yourself is never overwritten. --reinstall installs the pinned version.
#
# Usage: install.sh [options]
#   --method <name>   how to install (default: $POLKA_INSTALL_METHOD, else the `method` file
#                     next to this script). One of the files in methods/.
#   --ref <ref>       install this branch, tag, or commit instead of the pinned commit.
#   --reinstall       install even if polka is already installed.
#   --check           only report; exit 1 if polka is missing or not at the wanted commit.
#   -n, --dry-run     show what would happen.
#
# Environment:
#   POLKA_INSTALL_METHOD   default method
#   POLKA_BINDIR           where the binary goes (default: ~/.local/bin)
#   POLKA_REPO             polka's git URL (default: https://github.com/rewgs/polka.git)
#   POLKA_SRC              checkout used by the clone method (default: ~/src/polka)
#   DESKTOP=0              don't write the app launcher entry
#
# Adding a method: create methods/<name>.sh defining two functions:
#   method_check            exit status 0 if the method can run here; otherwise print why.
#   method_install <commit> install polka at <commit> into $POLKA_BINDIR.
# They can use: run (honors --dry-run), log, $DOTFILES, $SUBMODULE, $POLKA_REPO, $POLKA_BINDIR.

set -eu

INSTALL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES="$(git -C "${INSTALL_DIR}" rev-parse --show-toplevel)"
SUBMODULE="polka/src"

POLKA_BINDIR="${POLKA_BINDIR:-$HOME/.local/bin}"
POLKA_REPO="${POLKA_REPO:-https://github.com/rewgs/polka.git}"
POLKA_SRC="${POLKA_SRC:-$HOME/src/polka}"

METHOD="${POLKA_INSTALL_METHOD:-}"
REF=""
REINSTALL=false
CHECK=false
DRY_RUN=false

log() { echo "polka install: $*"; }
die() { echo "polka install: $*" >&2; exit 1; }

run() {
    if $DRY_RUN; then
        echo "[dry-run] $*"
    else
        "$@"
    fi
}

while [[ $# -gt 0 ]]; do
    case "$1" in
    --method) METHOD="$2"; shift ;;
    --ref) REF="$2"; shift ;;
    --reinstall) REINSTALL=true ;;
    --check) CHECK=true ;;
    -n | --dry-run) DRY_RUN=true ;;
    *) die "unknown option: $1" ;;
    esac
    shift
done

if [[ -z "${METHOD}" ]]; then
    METHOD="$(tr -d '[:space:]' < "${INSTALL_DIR}/method")"
fi
METHOD_FILE="${INSTALL_DIR}/methods/${METHOD}.sh"
if [[ ! -f "${METHOD_FILE}" ]]; then
    available=""
    for f in "${INSTALL_DIR}"/methods/*.sh; do
        f="${f##*/}"
        available="${available} ${f%.sh}"
    done
    die "unknown method '${METHOD}'. Available:${available}"
fi
# shellcheck source=/dev/null
source "${METHOD_FILE}"

# The pinned commit: what the submodule points at in these dotfiles' index.
pinned_commit() {
    git -C "${DOTFILES}" ls-files -s "${SUBMODULE}" | awk '{print $2}'
}

# Resolves a branch/tag to a commit on POLKA_REPO; a hex string is taken as a commit.
resolve_ref() {
    local ref="$1" commit
    if [[ "${ref}" =~ ^[0-9a-f]{7,40}$ ]]; then
        echo "${ref}"
        return
    fi
    commit="$(git ls-remote "${POLKA_REPO}" "${ref}" "refs/tags/${ref}^{}" | awk 'NR==1{print $1}')"
    [[ -n "${commit}" ]] || die "can't find '${ref}' in ${POLKA_REPO}"
    echo "${commit}"
}

# The commit the installed polka was built from, or "" (not installed, or too old to say).
installed_commit() {
    local polka
    polka="$(command -v polka 2>/dev/null || true)"
    [[ -n "${polka}" ]] || polka="${POLKA_BINDIR}/polka"
    [[ -x "${polka}" ]] || return 0
    "${polka}" version --commit 2>/dev/null || true
}

# Commits match if one is a prefix of the other (go install builds only know 12 characters).
same_commit() {
    [[ -n "$1" && -n "$2" ]] || return 1
    case "$1" in "$2"*) return 0 ;; esac
    case "$2" in "$1"*) return 0 ;; esac
    return 1
}

if [[ -n "${REF}" ]]; then
    WANT="$(resolve_ref "${REF}")"
    WANT_DESC="${REF} (${WANT:0:12})"
else
    WANT="$(pinned_commit)"
    [[ -n "${WANT}" ]] || die "no ${SUBMODULE} submodule in ${DOTFILES}; can't tell which polka to install"
    WANT_DESC="the pinned commit (${WANT:0:12})"
fi

if command -v polka > /dev/null 2>&1 || [[ -x "${POLKA_BINDIR}/polka" ]]; then
    HAVE="$(installed_commit)"
    if same_commit "${HAVE}" "${WANT}" && ! $REINSTALL; then
        log "polka is installed, at ${WANT_DESC}."
        exit 0
    fi
    if ! $REINSTALL; then
        log "polka is installed, but not at ${WANT_DESC}: it's at ${HAVE:-an unknown commit}."
        log "Leaving it alone. Re-run with --reinstall to install ${WANT_DESC}."
        $CHECK && exit 1
        exit 0
    fi
else
    log "polka isn't installed."
    $CHECK && exit 1
fi
$CHECK && exit 0

method_check || die "the '${METHOD}' method can't run here (see above). Try another: --method <name>."

log "installing ${WANT_DESC} with the '${METHOD}' method..."
run mkdir -p "${POLKA_BINDIR}"
method_install "${WANT}"

if ! $DRY_RUN; then
    HAVE="$("${POLKA_BINDIR}/polka" version --commit 2>/dev/null || true)"
    same_commit "${HAVE}" "${WANT}" || die "installed, but ${POLKA_BINDIR}/polka reports commit '${HAVE}', not ${WANT:0:12}"
    log "installed ${POLKA_BINDIR}/polka (${HAVE:0:12})."
fi

case ":${PATH}:" in
*":${POLKA_BINDIR}:"*) ;;
*) log "note: ${POLKA_BINDIR} isn't on your PATH." ;;
esac

# The app launcher entry (Linux): `theme` in fuzzel etc. Needs polka's config to be linked.
if [[ "${DESKTOP:-1}" == 1 && "$(uname -s)" == Linux ]]; then
    run "${POLKA_BINDIR}/polka" theme desktop \
        || log "couldn't write the launcher entry; run \`polka theme desktop\` once polka's config is linked."
fi
