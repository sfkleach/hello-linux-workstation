#!/usr/bin/env bash
# scripts/update-versions.sh — bumps versions.sh in place for whichever
# pinned tool is both behind upstream and has a reliable version lookup.
# Unlike check-versions.sh, this one writes — it edits versions.sh, but
# never touches an actual install (no module re-run, no uninstall). Review
# the diff and re-run the relevant module yourself afterwards. Run via
# `just update`.
set -uo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSIONS_FILE="$ROOT_DIR/versions.sh"
source "$VERSIONS_FILE"
source "$ROOT_DIR/scripts/lib-versions.sh"

bump() {
    local var_name="$1" current="$2" latest="$3"
    if [[ -z "$latest" ]]; then
        echo "  $var_name: couldn't determine the latest version — left as $current."
    elif is_version_newer "$current" "$latest"; then
        sed -i "s/^${var_name}=\"[^\"]*\"/${var_name}=\"${latest}\"/" "$VERSIONS_FILE"
        echo "  $var_name: $current -> $latest"
    else
        echo "  $var_name: $current is already current (or newer than what was found)."
    fi
}

echo "Checking upstream and updating versions.sh where possible…"
echo
bump "GO_VERSION" "$GO_VERSION" "$(latest_go_version)"
bump "SMARTGIT_VERSION" "$SMARTGIT_VERSION" "$(latest_smartgit_version)"
bump "PROTONMAIL_VERSION" "$PROTONMAIL_VERSION" "$(latest_protonmail_version)"
echo
echo "Review with 'git diff versions.sh'. A bumped variable only changes the"
echo "pin — it doesn't reinstall anything. Re-run the matching module (and,"
echo "for Go/SmartGit, remove the existing install first) to actually upgrade."
