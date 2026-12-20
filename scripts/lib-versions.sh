#!/usr/bin/env bash
# scripts/lib-versions.sh — shared "what's the latest upstream version"
# lookups and version-comparison helper, used by both check-versions.sh
# (report only) and update-versions.sh (writes the result into versions.sh).
# Never run on its own — sourced by both of those.

latest_go_version() {
    curl -fsSL 'https://go.dev/dl/?mode=json' 2>/dev/null | grep -oP '"version":\s*"go\K[^"]+' | head -1
}

latest_smartgit_version() {
    curl -fsSL 'https://www.syntevo.com/smartgit/download/' 2>/dev/null | grep -oP 'smartgit-\K[0-9]+_[0-9]+_[0-9]+' | head -1
}

latest_protonmail_version() {
    curl -fsSL 'https://proton.me/mail/download' 2>/dev/null | grep -oP '/mail/linux/\K[0-9]+\.[0-9]+\.[0-9]+' | head -1
}

# is_version_newer CURRENT LATEST — true (exit 0) only if LATEST sorts
# strictly after CURRENT. Uses `sort -V`, which copes fine with the
# underscore-separated SmartGit scheme (26_1_052) as well as ordinary
# dotted semver — it just compares runs of digits in sequence, whatever
# the separator between them.
is_version_newer() {
    local current="$1" latest="$2"
    [[ -z "$latest" || "$current" == "$latest" ]] && return 1
    [[ "$(printf '%s\n%s\n' "$current" "$latest" | sort -V | tail -1)" == "$latest" ]]
}
