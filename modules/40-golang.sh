#!/usr/bin/env bash
# modules/40-golang.sh — official Go toolchain. Installs fresh, or upgrades
# in place, whenever GO_VERSION in versions.sh is ahead of what's actually
# installed (checked via `go version`) — so bumping the pin and re-running
# this module (directly, via `just upgrade`, or as part of a full
# setup/retry) is all it takes to upgrade.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../versions.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../scripts/lib-versions.sh"

INSTALLED_VERSION=""
# Fall back to the install location: PATH may not include it yet on a first run.
GO_BIN=$(command -v go || echo /usr/local/go/bin/go)
if [[ -x "$GO_BIN" ]]; then
    INSTALLED_VERSION=$("$GO_BIN" version 2>/dev/null | grep -oP 'go\K[0-9]+\.[0-9]+(\.[0-9]+)?') || true
fi

if [[ -n "$INSTALLED_VERSION" ]] && ! is_version_newer "$INSTALLED_VERSION" "$GO_VERSION"; then
    success "Go $INSTALLED_VERSION already satisfies the $GO_VERSION pin."
else
    case "$(uname -m)" in
        x86_64)          ARCH=amd64 ;;
        aarch64|arm64)   ARCH=arm64 ;;
        armv6l|armv7l)   ARCH=armv6l ;;
        i386|i686)       ARCH=386 ;;
        *)               die "Unsupported architecture: $(uname -m)" ;;
    esac
    FILENAME="go${GO_VERSION}.linux-${ARCH}.tar.gz"
    if [[ -n "$INSTALLED_VERSION" ]]; then
        info "Upgrading Go ${INSTALLED_VERSION} -> ${GO_VERSION}…"
    else
        info "Installing Go ${GO_VERSION}…"
    fi
    GO_ARCHIVE="$(mktemp --suffix=.tar.gz)"
    trap 'rm -f "$GO_ARCHIVE"' EXIT
    curl -fsSL "https://go.dev/dl/${FILENAME}" -o "$GO_ARCHIVE"

    EXPECTED_SHA=$(curl -fsSL 'https://go.dev/dl/?mode=json' \
        | grep -A4 "\"filename\": *\"${FILENAME}\"" \
        | grep -Po '"sha256": *"\K[^"]*' | head -1) || true
    if [[ -n "$EXPECTED_SHA" ]]; then
        echo "${EXPECTED_SHA}  ${GO_ARCHIVE}" | sha256sum -c - \
            || die "Go archive checksum mismatch — aborting."
    else
        warn "Could not fetch Go's official checksum for ${FILENAME} — installing unverified."
    fi

    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf "$GO_ARCHIVE"
    success "Go ${GO_VERSION} installed at /usr/local/go."
fi

