# List available recipes.
default:
    @just --list

# Run (or re-run) the full setup — safe after a partial failure, since every module skips work already done.
setup:
    ./setup.sh

# Alias for `setup` — use this after a module failed partway through a run.
retry: setup

# Run a single module by name or number, e.g. `just module rust` or `just module 50`.
module name:
    #!/usr/bin/env bash
    set -euo pipefail
    shopt -s nullglob
    matches=(modules/*"{{ name }}"*.sh)
    if [[ ${#matches[@]} -eq 0 ]]; then
        echo "No module matching '{{ name }}'." >&2
        exit 1
    elif [[ ${#matches[@]} -gt 1 ]]; then
        echo "Ambiguous module selector '{{ name }}' matches:" >&2
        printf '  %s\n' "${matches[@]}" >&2
        exit 1
    fi
    echo "Running ${matches[0]}"
    bash "${matches[0]}"

# List all modules in run order.
list:
    @ls modules/*.sh | xargs -n1 basename

# Syntax-check setup.sh and every module (no changes made).
check:
    #!/usr/bin/env bash
    set -euo pipefail
    for f in setup.sh versions.sh lib/*.sh modules/*.sh scripts/*.sh; do
        bash -n "$f" && echo "OK: $f"
    done

# Report any pinned versions.sh entries (Go, SmartGit, Proton Mail) that are behind upstream. Read-only.
versions:
    @./scripts/check-versions.sh

# Bump versions.sh in place for whichever pinned tool is behind and has a reliable upstream lookup. Doesn't reinstall anything.
update:
    @./scripts/update-versions.sh

# Re-run the version-pinned modules (Go, SmartGit, Proton Mail). Each only reinstalls if versions.sh's pin is ahead of what's actually installed — safe to run any time, usually a fast no-op.
upgrade:
    bash modules/40-golang.sh
    bash modules/99-smartgit.sh
    bash modules/77-protonmail.sh

# Export your current personal Claude Code skills (~/.claude/skills/, excluding synced/) into dotfiles/claude-skills/.
export-skills:
    @./scripts/export-claude-skills.sh
