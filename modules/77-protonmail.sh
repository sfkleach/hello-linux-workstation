#!/usr/bin/env bash
# modules/77-protonmail.sh — Proton Mail desktop app, from the official
# .deb (no apt repo is published). Replaces an earlier attempt at Proton
# Mail Bridge, which kept breaking itself via its own auto-updater.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../versions.sh"

if command -v proton-mail &>/dev/null; then
    success "Proton Mail already installed."
    exit 0
fi

# PROTONMAIL_VERSION is pinned in versions.sh — bump it there (by hand, or
# via `just update`) when a newer release is wanted.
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
success "Proton Mail ${PROTONMAIL_VERSION} installed."
