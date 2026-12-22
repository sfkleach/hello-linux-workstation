#!/usr/bin/env bash
# modules/77-protonmail.sh — Proton Mail desktop app, from the official
# .deb (no apt repo is published). Replaces an earlier attempt at Proton
# Mail Bridge, which kept breaking itself via its own auto-updater.
# Upgrades in place whenever PROTONMAIL_VERSION in versions.sh is ahead of
# what's installed — tracked via a marker file, since apt doesn't give
# this module a clean per-package name to query directly.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../versions.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../scripts/lib-versions.sh"

VERSION_MARKER="$HOME/.cache/hello-linux-workstation/protonmail-version"

INSTALLED_VERSION=""
[[ -f "$VERSION_MARKER" ]] && INSTALLED_VERSION=$(cat "$VERSION_MARKER")

if command -v proton-mail &>/dev/null && [[ -n "$INSTALLED_VERSION" ]] && ! is_version_newer "$INSTALLED_VERSION" "$PROTONMAIL_VERSION"; then
    success "Proton Mail $INSTALLED_VERSION already satisfies the $PROTONMAIL_VERSION pin."
    exit 0
fi

if command -v proton-mail &>/dev/null && [[ -z "$INSTALLED_VERSION" ]]; then
    warn "Proton Mail is installed but predates version tracking — reinstalling $PROTONMAIL_VERSION to establish it."
fi

# The filename itself is fixed ("-beta" and all); only the version in the path changes.
DEB_URL="https://proton.me/download/mail/linux/${PROTONMAIL_VERSION}/ProtonMail-desktop-beta.deb"

info "Installing Proton Mail ${PROTONMAIL_VERSION}…"
PROTONMAIL_DEB="$(mktemp --suffix=.deb)"
trap 'rm -f "$PROTONMAIL_DEB"' EXIT
if ! curl -fLo "$PROTONMAIL_DEB" "$DEB_URL"; then
    warn "Could not fetch Proton Mail from $DEB_URL"
    warn "Check https://proton.me/mail/download for the current version/URL and update this module."
    exit 1
fi

sudo apt-get install -y "$PROTONMAIL_DEB"
mkdir -p "$(dirname "$VERSION_MARKER")"
echo "$PROTONMAIL_VERSION" > "$VERSION_MARKER"
success "Proton Mail ${PROTONMAIL_VERSION} installed."
