---
name: wrap-up-session
description: Wrap up a session so the work can be picked up on another machine - write a continuation note, commit
  uncommitted work as a [wip] commit, and push the branch to origin. Run only when the user types /wrap-up-session.
disable-model-invocation: true
---

# Wrap up a session for another machine

The aim is that the user can sit down at a different computer, fetch, and carry on with nothing left behind on
this one. Running this command is the user's explicit request to commit and push the current branch, which
overrides the usual "commit only when asked, the user pushes" rule for this run only. Every other rule still
holds: no `Co-Authored-By` trailer, never `git stash`, never delete branches.

Work through the steps in order. Report briefly as you go; save the full summary for the end.

## 1. Survey the state

Run these and read the results before changing anything:

- `git status --porcelain=v1 --branch`, `git log --oneline -5`, and `git branch -vv`.
- `git stash list`.
- `gh pr view --json number,url,state,reviewDecision` for the current branch, if `gh` is available. Ignore failure.

Stop and ask the user if any of these hold, because the rest of the steps assume they don't:

- **The current branch is `main` (or the default branch).** Never push it. Ask whether to move the work onto a
  new feature branch first, and suggest a name.
- **A merge, rebase, cherry-pick or bisect is in progress.** Committing in the middle of one is wrong.
- **Detached HEAD.**

## 2. Find the current task

Tasks live in `docs/tasks/`: `todo/` for tasks not started, `done/` for finished ones, and in-progress tasks as
dated folders directly under `docs/tasks/`. Pick the task folder by, in order:

1. A folder under `docs/tasks/` (not in `todo/` or `done/`) whose name matches the branch's topic, for example
   branch `add/where-clause` and folder `2026-12-03-where-clause`.
2. The task this session has actually been working on, judged from the conversation.
3. If there's exactly one in-progress folder and nothing contradicts it, that one.

If none of these clearly identifies a task, put the note directly in `docs/tasks/` as
`docs/tasks/continuation-notes.md`. If the repository has no `docs/tasks/` at all, ask the user where to put it.
State which task you picked and why, in one line.

## 3. Write the continuation note

The file is `continuation-notes.md` in the task folder. If it already exists, **rewrite it** so it describes the
state now. Don't append a dated log: a stale earlier section is worse than none. Use relative links that work on
GitHub. Write in proper sentences, with lines wrapped at 120 characters.

The reader is Claude, or the user, on another machine, with the repository and none of this conversation. Include:

- **A heading line** saying what the file is for, the date written, and that it should be deleted (or folded into
  the task) when the task is done.
- **Where things stand.** What's finished, what's half done, the branch, and how it relates to `main` (commits
  ahead, any open PR and its review state). Name the WIP commit that this run is about to make, and what it holds.
- **What's next.** A concrete order of work with pointers into the code (`path:line` links), so the next session
  can start without rediscovering it.
- **Decisions and dead ends from this session.** Anything agreed in conversation but not yet written into the task
  or `docs/decisions/`, and approaches tried and rejected, with the reason. This is the context that's most easily
  lost.
- **Open questions** waiting on the user.
- **Points that are easy to get wrong.**
- **Local state that does not travel**: stashes, untracked or ignored files that matter (scratch data in `_build/`,
  local config), running servers or background jobs, environment variables, tools installed only here.
- **Working with the user.** Read the memory folder for this project (`MEMORY.md` and the files it lists) and
  `~/.claude/CLAUDE.md`, and summarise the preferences that matter for this task, since memory stays on this
  machine. Mark any memory written or changed during this session, so the user can copy it across if they don't sync
  memory.
- **Resuming**: the commands to run on the other machine, for example
  `git fetch origin && git switch <branch> && git pull --ff-only`, and a reminder that the `[wip]` commit is to be
  squashed or reworded before the PR is merged.

Don't put secrets, tokens or credentials in the note.

## 4. Commit as work in progress

- Look at every untracked file before adding it. Don't commit anything that looks like a secret (`.env`, keys,
  `credentials*`, `settings.local.json`), anything that should be ignored (build output, editor files), or large
  binaries. List anything you left out and why, and ask if you're unsure.
- Stage the rest, including the continuation note, by explicit path or `git add -A` after the check above.
- Commit with a message whose subject starts with `[wip]`, for example:

  ```
  [wip] Parse the where clause in types files

  Work in progress, committed to move to another machine. See
  docs/tasks/2026-12-03-where-clause/continuation-notes.md for where it stands.
  ```

  The subject summarises the work in progress, not "wrap up". Don't add a `Co-Authored-By` trailer or any other
  attribution line.
- If there's nothing to commit besides the note, commit just the note, still with `[wip]`.
- Don't amend an earlier commit, and don't squash: either would rewrite history that may already be on origin.

## 5. Push

- `git push -u origin <branch>` (`-u` sets the upstream if it's missing).
- **If the push is rejected as non-fast-forward**, don't force straight away. Run `git fetch origin` and show the
  user both sides of the divergence: `git log --oneline HEAD..origin/<branch>` (on origin only) and
  `git log --oneline origin/<branch>..HEAD` (local only). Commits that exist only on origin are often work pushed
  from the *other* machine, and a force push would destroy them. Recommend `git pull --rebase` when origin has
  commits that this machine lacks. Offer a force push only when the remote-only commits are clearly superseded,
  for example an earlier version of a history rewritten here. Then ask for explicit approval, naming the commits
  that would be lost, and if approved use `git push --force-with-lease`, never plain `--force`.
- After pushing, confirm `git rev-parse HEAD` equals `git rev-parse origin/<branch>` and `git status` is clean.

## 6. Check the other branches

The user's rule is that work can be picked up elsewhere only once it's on the forge.

- List every local branch with commits that aren't on its upstream (`ahead N` in `git branch -vv`), and every local
  branch with no upstream that has commits not on `main`. Ignore branches whose upstream is `gone`; to the user that
  means "merged", and they must not be deleted.
- Don't push them automatically. List them with their ahead counts and ask which, if any, to push.
- Mention any stashes from step 1: they never leave this machine. Name each one with its branch, so the user can
  decide whether to turn it into a branch before leaving. Don't apply, pop or drop them.

## 7. Report

End with a short summary:

- The note's path.
- The WIP commit (short hash and subject) and the push result, with the PR URL if there is one.
- What was left uncommitted, and why.
- Other branches still not on the forge, and any stashes.
- Memory changed this session that the user may want to carry across.
- The one-line command to resume on the other machine.
