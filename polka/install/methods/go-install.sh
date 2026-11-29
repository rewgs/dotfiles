# shellcheck shell=bash
# Install method: `go install github.com/rewgs/polka/cmd/polka@<commit>`. No checkout needed;
# Go downloads and builds that commit. (Commits before cmd/polka existed can't be installed
# this way.)

method_check() {
    command -v go > /dev/null 2>&1 || { echo "  needs go, which isn't installed"; return 1; }
}

method_install() {
    local commit="$1"
    run env GOBIN="${POLKA_BINDIR}" go install "github.com/rewgs/polka/cmd/polka@${commit}"
}
