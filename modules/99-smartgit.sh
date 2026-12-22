#!/usr/bin/env bash
# modules/99-smartgit.sh — SmartGit, installed from the official tarball
# (syntevo explicitly doesn't recommend the .deb bundle). Runs last, after
# everything else has had a chance to install. Upgrades in place whenever
# SMARTGIT_VERSION in versions.sh is ahead of what's installed — tracked
# via a marker file inside the install dir, since there's no `smartgit
# --version` this module can confidently rely on.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../versions.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../scripts/lib-versions.sh"

INSTALL_DIR="/opt/smartgit"
VERSION_MARKER="$INSTALL_DIR/.hlw-pinned-version"

INSTALLED_VERSION=""
[[ -f "$VERSION_MARKER" ]] && INSTALLED_VERSION=$(cat "$VERSION_MARKER")

if command -v smartgit &>/dev/null && [[ -n "$INSTALLED_VERSION" ]] && ! is_version_newer "$INSTALLED_VERSION" "$SMARTGIT_VERSION"; then
    success "SmartGit $INSTALLED_VERSION already satisfies the $SMARTGIT_VERSION pin."
    exit 0
fi

if command -v smartgit &>/dev/null && [[ -z "$INSTALLED_VERSION" ]]; then
    warn "SmartGit is installed but predates version tracking — reinstalling $SMARTGIT_VERSION to establish it."
fi

info "Installing SmartGit ${SMARTGIT_VERSION}…"
SMARTGIT_ARCHIVE="$(mktemp --suffix=.tar.gz)"
EXTRACT_DIR="$(mktemp -d)"
trap 'rm -f "$SMARTGIT_ARCHIVE"; rm -rf "$EXTRACT_DIR"' EXIT
curl -fLo "$SMARTGIT_ARCHIVE" \
    "https://download.smartgit.dev/smartgit/smartgit-${SMARTGIT_VERSION}-linux-amd64.tar.gz"
tar -C "$EXTRACT_DIR" -xzf "$SMARTGIT_ARCHIVE"

# Don't assume the archive's internal layout — find the launcher wherever it lands.
LAUNCHER=$(find "$EXTRACT_DIR" -maxdepth 3 -name "smartgit.sh" -path "*/bin/*" | head -1)
if [[ -z "$LAUNCHER" ]]; then
    warn "Extracted SmartGit but couldn't find bin/smartgit.sh under $EXTRACT_DIR — check the archive layout manually."
    exit 1
fi
UNPACKED_ROOT=$(dirname "$(dirname "$LAUNCHER")")

sudo rm -rf "$INSTALL_DIR"
sudo mv "$UNPACKED_ROOT" "$INSTALL_DIR"
echo "$SMARTGIT_VERSION" | sudo tee "$VERSION_MARKER" >/dev/null
sudo ln -sf "$INSTALL_DIR/bin/smartgit.sh" /usr/local/bin/smartgit
success "SmartGit ${SMARTGIT_VERSION} installed to $INSTALL_DIR (launch: smartgit)."

if [[ -x "$INSTALL_DIR/bin/add-menuitem.sh" ]]; then
    info "Creating SmartGit menu item…"
    "$INSTALL_DIR/bin/add-menuitem.sh"
    success "SmartGit menu item created."
else
    warn "No bin/add-menuitem.sh found under $INSTALL_DIR — skipping menu item."
fi
