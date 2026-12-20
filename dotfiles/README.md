# dotfiles/

Personal environment config that gets synced into `$HOME` on a machine
running `setup.sh` — not literal dot-prefixed files necessarily, but
things in the same spirit: personal rather than general-purpose, and
synced into a hidden home directory rather than installed as a package.

| Directory | Synced into | How |
|-----------|-------------|-----|
| `bashrc.d/` | `~/.bashrc` | `setup.sh` appends one guarded `source` line pointing at `bashrc.d/path.sh`; see that file for what it wires up (cargo, Go, `uv`, `fnm`). |
| `claude-skills/` | `~/.claude/skills/` | `modules/91-claude-skills.sh` copies each skill directory across. Populated by running `just export-skills` on whichever machine you actually edit a skill on — see `claude-skills/README.md`. |

Each subdirectory's own README (where it has one) covers its specific
sync mechanism and direction in more detail than this one does.
