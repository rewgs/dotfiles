# shellcheck shell=bash
# Install method: `go install github.com/rewgs/polka/cmd/polka@<commit>`. No checkout needed;
# Go downloads and builds that commit. (Commits before cmd/polka existed can't be installed
# this way.)

method_check() {
    command -v go > /dev/null 2>&1 || { echo "  needs go, which isn't installed"; return 1; }
}

method_install() {
    local commit="$1" pkg="github.com/rewgs/polka/cmd/polka@$1"
    if run env GOBIN="${POLKA_BINDIR}" go install "${pkg}"; then
        return 0
    fi
    # Go's public module proxy and checksum database can lag behind GitHub, and cache "not
    # found" for a while (e.g. a commit pushed minutes ago). Fetching straight from GitHub with
    # git sidesteps both.
    log "go's module proxy couldn't provide ${commit:0:12}; retrying straight from GitHub..."
    run env GOBIN="${POLKA_BINDIR}" GOPRIVATE="github.com/rewgs/polka${GOPRIVATE:+,${GOPRIVATE}}" go install "${pkg}"
}
