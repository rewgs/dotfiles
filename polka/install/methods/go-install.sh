# shellcheck shell=bash
# Install method: `go install github.com/rewgs/polka/cmd/polka@<commit>`. No checkout needed;
# Go downloads and builds that commit. (Commits before cmd/polka existed can't be installed
# this way.)

method_check() {
    command -v go > /dev/null 2>&1 || { echo "  needs go, which isn't installed"; return 1; }
}

method_install() {
    local commit="$1" private
    # The polka repo is private, so Go must fetch it with git directly (using your GitHub
    # credentials, e.g. an SSH key via `url.git@github.com:.insteadOf https://github.com/`)
    # instead of through the public module proxy and checksum database, which can't see it.
    private="github.com/rewgs/polka${GOPRIVATE:+,${GOPRIVATE}}"
    run env GOBIN="${POLKA_BINDIR}" GOPRIVATE="${private}" go install "github.com/rewgs/polka/cmd/polka@${commit}"
}
