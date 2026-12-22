# hello-linux-workstation

Sets up my Linux Mint workstation from a fresh install, and doubles as my
dotfiles repo.

## Quick start

```bash
git clone https://github.com/sfkleach/hello-linux-workstation.git
cd hello-linux-workstation
./setup.sh
```

`setup.sh` runs every script under `modules/` in order. Each module is
**idempotent** — it checks what's already installed and only does the work
that's missing, so it's safe to re-run any time (e.g. after adding a new
module, or on a machine that already has some tools installed).

## Using `just` (after the first run)

The very first run has to be `./setup.sh` directly — `just` itself doesn't
exist yet on a fresh machine (it's installed by `15-just.sh`). Once that's
done, `Justfile` is there mainly to document and make convenient the
commands you'd otherwise have to remember:

```bash
just setup          # re-run everything (same as ./setup.sh)
just retry          # alias for the above, for after a module failed
just module rust    # re-run just one module, by name or number
just list           # show every module in run order
just check          # bash -n syntax-check everything, no changes made
just versions       # report which versions.sh pins are behind upstream
just update         # bump versions.sh in place for whichever can be auto-checked
just upgrade        # apply versions.sh: upgrade whatever's installed but behind its pin
just export-skills  # copy your personal Claude Code skills into this repo
```

## What it sets up

| Module | Installs |
|--------|----------|
| `05-folders.sh` | Standard top-level folders: `~/org`, `~/com`, `~/projects` |
| `10-essentials.sh` | System upgrade (once per day), `build-essential`, `curl`, `wget`, `jq`, `htop`, `tree`, `ripgrep`, `fd-find`, `bat` |
| `15-just.sh` | `just`, via its official prebuilt-binary installer, to `~/.local/bin` |
| `20-git.sh` | `git` + global config, SSH key (only if `~/.ssh` has none at all), `lazygit` |
| `30-python.sh` | `uv` |
| `40-golang.sh` | Go (official tarball, `/usr/local/go`) |
| `45-haxe.sh` | Haxe + Neko, via the `haxe/releases` PPA |
| `50-rust.sh` | Rust via `rustup` |
| `60-node.sh` | `fnm` + Node LTS (only needed to install the Claude Code CLI below) |
| `70-vscode.sh` | VS Code (extensions are managed manually, not by this script) |
| `73-keepassxc.sh` | KeePassXC (Mint's native package) |
| `75-chromium.sh` | Chromium (Mint's native package, not Ubuntu's Snap wrapper) |
| `76-typora.sh` | Typora, via its own apt repo |
| `77-protonmail.sh` | Proton Mail desktop app, from the official `.deb` |
| `78-balena-etcher.sh` | balenaEtcher, from the official Linux zip, unpacked to `/opt/balenaEtcher` |
| `80-podman.sh` | Podman + `podman-compose` |
| `90-claude-code.sh` | Claude Code CLI (`npm install -g @anthropic-ai/claude-code`) |
| `91-claude-skills.sh` | Personal Claude Code skills from `dotfiles/claude-skills/` → `~/.claude/skills/` |
| `98-keybase.sh` | Keybase, from the official `.deb`, then `run_keybase` to finish setup |
| `99-smartgit.sh` | SmartGit, from the official tarball, unpacked to `/opt/smartgit`, with its desktop menu item |

`just` defaults to the prebuilt-binary install. To build it from source
instead, `cargo install just` works fine once `50-rust.sh` has run.

`98-keybase.sh` and `99-smartgit.sh` run last on purpose: both depend on
third-party download URLs outside apt, which have already proven flakier
in practice than a normal `apt install` (SmartGit's old apt-repo approach
hit a 404 on syntevo's published key). `run_keybase` opens the app for
interactive account setup — that last step isn't scriptable. SmartGit's
version is a hardcoded string in its module — bump `SMARTGIT_VERSION`
from [the download page](https://www.syntevo.com/smartgit/download/)
when you want a newer release. If a module fails, `setup.sh` prints a
warning and keeps going rather than aborting the whole run — re-run
`./setup.sh` (or just the one failed module) once it's fixed.

`77-protonmail.sh` follows the same pattern as SmartGit: Proton doesn't
publish an apt repo for the desktop app, just versioned `.deb` downloads,
so the version is a hardcoded `PROTONMAIL_VERSION` string — bump it from
[the download page](https://proton.me/mail/download) if the module
reports it can't fetch the current one. (An earlier attempt used Proton
Mail Bridge instead, but it kept breaking itself via its own
auto-updater, so it's been dropped in favor of the desktop app.)

## Skipping the apt update/upgrade of already-installed packages

Every `apt install` call goes through `apt_install_if_missing` in
`lib/common.sh`, which checks `command -v` for each package's "signature"
command before installing it — so re-running the script never re-installs
something that's already there. Most packages share their binary name
(`git` → `git`), but a few don't, so the call sites spell those out with a
`package:command` override, e.g.:

```bash
apt_install_if_missing ripgrep:rg fd-find:fdfind bat:batcat
```

Add new packages the same way if you extend a module.

## Shell integration

`setup.sh` appends one `source` line to `~/.bashrc` (guarded so it's only
added once) pointing at `dotfiles/bashrc.d/path.sh`, which wires up `PATH`
for cargo, Go, `uv`, and `fnm`. Start a new shell (or `source ~/.bashrc`)
after the first run to pick it up.

## Running a single module

Since modules are just standalone scripts, you can re-run one on its own:

```bash
./modules/50-rust.sh
```

## Syncing your personal Claude Code skills

`~/.claude/skills/` holds two kinds of thing: a `synced/` directory that
Claude Code itself manages (never touched by either side of this), and
whatever personal skills you've hand-authored or installed yourself
alongside it — those are what this syncs.

- **Capture them into the repo**, on whichever machine you actually edited
  a skill on:
  ```bash
  just export-skills
  ```
  This copies everything in `~/.claude/skills/` except `synced/` into
  `dotfiles/claude-skills/`, removing the repo's copy of anything that no
  longer exists on the machine, so the repo doesn't accumulate stale
  skills. Review with `git status`/`git diff` and commit when ready.

- **Install them on a machine**, as part of `./setup.sh` or on their own:
  ```bash
  just module claude-skills
  ```
  This is a plain copy, not a symlink: editing an installed skill doesn't
  change the repo, and running it again re-syncs every skill from the
  repo, overwriting any same-named directory already on the machine —
  that's intentional, not a bug. The repo is the source of truth in this
  direction; `export-skills` is the source of truth in the other.

## Pinned versions: checking, bumping, and applying

Most tools install "whatever is currently latest" automatically (rustup,
uv, fnm, the `just`/lazygit/balenaEtcher installers all check upstream
themselves). Three don't, because they have no real update API and have
to be pinned to a specific version: Go, SmartGit, and Proton Mail. Their
pins live in one place, `versions.sh` at the repo root — each of the
three modules `source`s it rather than declaring its own version string.

```bash
just versions   # read-only report: which pins are behind upstream
just update     # writes versions.sh: bumps whichever pin both has a
                 # reliable upstream lookup and is behind it
just upgrade    # applies versions.sh: upgrades whatever's actually
                 # installed but behind its pin
```

`versions.sh` is meant to be hand-edited just as often as auto-bumped —
`just update` is a convenience for the two tools with a checkable
upstream (Go's real API; SmartGit's page scrape), not a requirement.
Proton Mail's download page doesn't expose anything scrapeable, so
`just update` always leaves that pin alone — same `latest=?` result
`just versions` already reports for it.

**`just upgrade` is the one that actually does something to your
machine.** Each of the three modules checks what it finds already
installed against its `versions.sh` pin — Go via `go version` directly;
SmartGit and Proton Mail via a small marker file written at install time,
since neither has a version query this script can rely on — and only
reinstalls when the pin is genuinely *ahead* of what's there. Already
current, or installed newer than the pin (nobody's downgraded anything
here): it's a no-op. Not installed at all: it installs fresh, same as
ever. So after hand-editing (or `just update`-ing) `versions.sh`, either
`just upgrade` (all three at once) or `just module golang` (just the one
you care about) applies it — no separate "remove the old install first"
step needed any more.

