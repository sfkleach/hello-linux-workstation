#!/usr/bin/env bash
# modules/91-claude-skills.sh — copies personally-authored Claude Code
# skills from dotfiles/claude-skills/ in this repo into ~/.claude/skills/.
# Plain copies, not symlinks: editing an installed skill doesn't touch the
# repo — run scripts/export-claude-skills.sh on whichever machine you
# actually edited it on to capture the change back here. Re-running this
# module re-syncs every skill from the repo, overwriting any same-named
# directory already on the machine — that's intentional, not a bug: the
# repo is the source of truth for this module's direction.
set -euo pipefail
shopt -s nullglob
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

SKILLS_SRC="$(dirname "${BASH_SOURCE[0]}")/../dotfiles/claude-skills"
SKILLS_DEST="$HOME/.claude/skills"

SKILL_DIRS=("$SKILLS_SRC"/*/)
if [[ ${#SKILL_DIRS[@]} -eq 0 ]]; then
    info "No skills found under dotfiles/claude-skills/ — nothing to install."
    exit 0
fi

mkdir -p "$SKILLS_DEST"
count=0
for skill_dir in "${SKILL_DIRS[@]}"; do
    name="$(basename "$skill_dir")"
    [[ "$name" == "synced" ]] && continue  # never touch the platform-managed bucket
    rm -rf "${SKILLS_DEST:?}/$name"
    cp -a "$skill_dir" "$SKILLS_DEST/$name"
    info "Installed skill: $name"
    count=$((count + 1))
done

if [[ "$count" -eq 0 ]]; then
    info "Nothing to install (dotfiles/claude-skills/ only has its README)."
else
    success "Installed $count Claude Code skill(s) to ~/.claude/skills/."
fi
