#!/usr/bin/env bash
# scripts/check-versions.sh — report any pinned versions in versions.sh that
# are behind the current upstream release. Read-only: never installs or
# modifies anything, just compares and prints. Run via `just versions`.
set -uo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT_DIR/versions.sh"
source "$ROOT_DIR/scripts/lib-versions.sh"

report() {
    local name="$1" current="$2" latest="$3"
    if [[ -z "$latest" ]]; then
        printf "  %-14s current=%-14s latest=?             (couldn't determine — check manually)\n" "$name" "$current"
    elif [[ "$current" == "$latest" ]]; then
        printf "  %-14s current=%-14s up to date\n" "$name" "$current"
    else
        printf "  %-14s current=%-14s latest=%-14s UPDATE AVAILABLE\n" "$name" "$current" "$latest"
    fi
}

echo "Checking versions.sh against upstream (best-effort; some of these"
echo "have no real API and are scraped from a download page):"
echo

report "Go" "$GO_VERSION" "$(latest_go_version)"
report "SmartGit" "$SMARTGIT_VERSION" "$(latest_smartgit_version)"
report "Proton Mail" "$PROTONMAIL_VERSION" "$(latest_protonmail_version)"

echo
echo "Everything else (just, lazygit, balenaEtcher, rustup, uv, fnm/Node,"
echo "VS Code, Chromium, Typora, Podman, KeePassXC, Keybase, Haxe, Claude Code CLI)"
echo "already installs whatever is currently latest — nothing to check."
echo
echo "Run 'just update' to automatically bump versions.sh for whichever of"
echo "the above is both behind and has a reliable upstream lookup."
