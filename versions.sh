# versions.sh — pinned versions for the tools that have no update API of
# their own and so can't just install "whatever is currently latest" (see
# README.md: "Checking for stale hardcoded versions"). Sourced directly by
# each affected module and by scripts/check-versions.sh /
# scripts/update-versions.sh — never run on its own.
#
# Bump these by hand, or run `just update` to do it automatically for
# whichever of these upstream actually exposes a reliable way to check.

GO_VERSION="1.27.1"
SMARTGIT_VERSION="26_1_052"
PROTONMAIL_VERSION="1.13.4"
