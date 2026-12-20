# dotfiles/claude-skills/

Personal Claude Code skills, captured from `~/.claude/skills/` — everything
except the `synced/` directory, which is platform-managed (populated by
Claude Code itself, not hand-authored) and is never touched by either side
of this sync.

- `scripts/export-claude-skills.sh` (or `just export-skills`) copies your
  current skills **from** `~/.claude/skills/` **into** this directory,
  ready to `git add`/commit/push.
- `modules/91-claude-skills.sh` copies **from** this directory **into**
  `~/.claude/skills/` on a machine running `setup.sh`.

Skills are plain copies, not symlinks: editing one on a machine doesn't
change this repo, and installing doesn't change what's on a machine beyond
overwriting same-named skill directories with the repo's copy. Re-run the
export step on whichever machine you actually edited a skill on to capture
the change back here.

This directory starts empty (just this README) until you run the export
script once.
