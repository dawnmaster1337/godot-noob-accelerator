---
name: save-work
description: Save work — "save", "save work", "commit", "is it ready to commit?", "ship check" (task save); "wrap up", "I'm done", "switching machines" (session save); "running out of usage" (quick save). Checks, commits on yes.
argument-hint: "[what this change is supposed to do]"
allowed-tools: Read Bash(git status *) Bash(git diff *) Bash(git log *) Bash(git ls-files *) Bash(git remote *) Bash(git rev-list *) Bash(tools/dev.sh *) Bash(gdlint *) Bash(gdformat *)
---

Work done: $ARGUMENTS

!`git status --short 2>/dev/null | head -30; true`

!`git log --oneline -3 2>/dev/null || echo "no commits yet"`

!`git remote -v 2>/dev/null | head -2; true`

!`cat .claude/godot-accel/save-work.md .claude/godot-accel/ship-check.md 2>/dev/null; true`

**Which size:** "wrap up", "I'm done", "switching machines", session ending → **session save**;
running out of usage → **quick save**; otherwise **task save**. Project steps (shown above, if
any) run before the commit.

## Gate (code, scene or resource changes)

1. **Lint:** `tools/dev.sh lint`; fix and re-run until clean. C#: `dotnet build`, fix every error.
2. **Every check:** `tools/dev.sh check` (the per-step runs were only the targeted ones). A fixed
   bug: update `docs/known-bugs.md`; prove its new check by reverting the fix once and watching
   it fail. Then play the change: a `playtester` agent in `.claude/agents/` gets the intent and
   a concrete scenario; otherwise `tools/dev.sh run [scene]`, and say what needs the user's eyes.
3. **Review at milestones only** (a roadmap milestone ends, a branch an agent built is merged,
   or the user asks): delegate to `adversarial-reviewer` with only the intent and the commit
   range, never your summary. Fix every CRITICAL and HIGH finding and the obvious ones; ask
   only where a finding touches a design decision. A second FIX FIRST → stop and show it.
4. `tools/dev.sh audit` and `tools/dev.sh budget`.

## Task save

1. **Plan tick:** tick the finished task (`- [x]`). A manifest? Each new third-party file has a row.
2. **Gate** as above (skip for docs-only changes).
3. **Secrets:** no API keys, tokens, private keys or `.env` files in the diff or in untracked
   files being added. Found one → stop and say so.
4. **Commit on the user's yes:** show the files, the checks' last line, **To try:** what to open
   and do, and a message (imperative, ≤ 72 characters). Stage **by path**; `git diff --cached
   --name-status` holds only those. A version number changes only when the user calls it a release.
5. **Push** if CLAUDE.md's commit rule says so. One line: saved, pushed, next.

## Session save (the task save, then)

1. **STATUS:** rewrite `docs/STATUS.md`: done (short), **Next** in the user's order, open
   questions (the only list), "Not yet seen working". Within its budget.
2. **Lessons and budgets:** run `trim-context`.
3. **Handoff:** could another machine pick this up from the repo alone? Decisions indexed, new
   setup steps in `docs/guides/setup-new-machine.md`, nothing important only in this chat.
4. Gate, secrets, commit on yes, push. Switching machines: "on the other machine, start
   `claude` in the project folder and say **resume**".

## Quick save (low on usage)

Skip the gate and trim. Write STATUS **Next** (what was being done, the exact next step, any
half-done file) in a few lines, check for secrets, commit on yes as work in progress, and push.

## Last line, always

**"Safe to /clear: yes"** only when everything is committed and pushed, or **"Safe to /clear: no,
because …"** (uncommitted files, unpushed commits, a question left open).
