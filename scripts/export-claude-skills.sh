#!/usr/bin/env bash
# scripts/export-claude-skills.sh — copies personally-authored skills from
# ~/.claude/skills/ (everything except the platform-managed synced/
# directory) into dotfiles/claude-skills/ in this repo, ready to review and
# commit. Run this on whichever machine you actually edited a skill on —
# it's the source of truth going the opposite direction from
# modules/91-claude-skills.sh.
set -euo pipefail
shopt -s nullglob

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT_DIR/lib/common.sh"

SKILLS_SRC="$HOME/.claude/skills"
SKILLS_DEST="$ROOT_DIR/dotfiles/claude-skills"

if [[ ! -d "$SKILLS_SRC" ]]; then
    die "No ~/.claude/skills/ directory found on this machine — nothing to export."
fi

mkdir -p "$SKILLS_DEST"

# Drop repo copies of skills that no longer exist on this machine, so the
# repo doesn't silently accumulate stale ones. Only ever touches directories
# here — never README.md or anything else that isn't a skill copy.
for existing in "$SKILLS_DEST"/*/; do
    name="$(basename "$existing")"
    [[ -d "$SKILLS_SRC/$name" ]] || { rm -rf "$existing"; info "Removed stale skill from repo: $name"; }
done

count=0
for skill_dir in "$SKILLS_SRC"/*/; do
    name="$(basename "$skill_dir")"
    [[ "$name" == "synced" ]] && continue
    rm -rf "${SKILLS_DEST:?}/$name"
    cp -a "$skill_dir" "$SKILLS_DEST/$name"
    info "Exported skill: $name"
    count=$((count + 1))
done

if [[ "$count" -eq 0 ]]; then
    warn "No personal skills found under ~/.claude/skills/ (only 'synced', or nothing at all)."
else
    success "Exported $count skill(s) to dotfiles/claude-skills/ — review with 'git status' and commit when ready."
fi
