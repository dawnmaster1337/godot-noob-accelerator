# How it works

The kit is a set of habits, written down so Claude follows them every session instead of
relearning them. This page explains the habits and why each exists. Each "why" is something that
went wrong in a real project without it.

<img src="../assets/docs/inside.svg" alt="Inside the kit: you say a few words to Claude Code, which reads the kit's skills (recipes your words start), hooks (run on their own), rules (how Claude behaves) and checks (tools/dev.sh). What it learns goes into your project's notes, plain files in git." width="100%">

## The loop

<img src="../assets/readme/loop.svg" alt="A loop of six steps: resume, pick one task, plan anything new, build and check, you play it, save work. Then start a fresh session." width="100%">

**resume** → ask for something → plan it if it's new → build in small steps → checks → **you play
it** → **save work** (commit on your yes) → … → **wrap up** (STATUS, lessons) → `/clear` or exit.

## 1. Starting a session

**What happens:** the session-start hook gives Claude a start-up note (or, if the session started
one folder too high or low, where the project really is): uncommitted and unpushed
work, what's in `inbox/`, STATUS's "Next" paragraph, whether `godot` is reachable, and your own
standing guard (`.claude/start-guard.md`). You say **resume**; Claude fetches, shows incoming
commits from your other machine and asks before pulling, reads `docs/STATUS.md`, looks for
half-done work from a rushed ending, processes the inbox (then empties it), and proposes **one
task** for the session: roadmap tasks are sized S/M/L, each with a "Done when" line, and the
first is a "green baseline" (every check passes) so later tasks can trust the checks.

**Why:** a hook's "0 commits not pushed" is not a fetch, and a machine once rebuilt work another
machine had already pushed. Sessions also end abruptly (usage limits), so resume looks for loose
ends instead of trusting the last summary. One task per session, then a fresh start, keeps the
chat short, so Claude works from the notes rather than from a long, half-remembered conversation.

**Coming back after a while,** or after a plugin update: bootstrap stamps the kit version into
the project, and the start-up note says when the project is behind. **update the kit** then adds
the new template files and merges new rule lines into the project's own versions, asking wherever
a kit line would change something the user wrote.

## 2. Planning

**What happens:** anything new and non-trivial goes through `plan-feature`. Claude asks the open
questions **one at a time, each with a recommendation** ("APR" takes it), records your answers in
a dated decision record, then writes a plan with a **Done =** paragraph a player could check and
small tasks, and waits for your OK. If GodotPrompter is installed, it loads the matching engine
skill and says which pattern it picked and which it rejected. If godot-sourcing is installed and
the feature needs an asset, a shader or a common system, it asks whether to find a ready-made one
or build it, and your answer (and pick) becomes part of the decision.

**Why:** a dozen questions at once get skimmed; one at a time with a default gets real answers
fast. A decision that lives only in chat is forgotten by the next session.

## 3. One home per fact

<img src="../assets/docs/homes.svg" alt="One home per fact: where we are and what's next in docs/STATUS.md; why it's that way in docs/decisions/; what each system does now in docs/systems/; bugs not fixed yet in docs/known-bugs.md; how you like to work in .claude/memory/; rules for Claude in CLAUDE.md and .claude/rules/." width="100%">

| Kind of fact | Its one home |
|---|---|
| Rules | `CLAUDE.md` (short) and `.claude/rules/` (by topic; some load only for matching files) |
| How you like to work | `.claude/memory/` (one fact per file: the rule, **Why**, **How to apply**) |
| Where we are, what's next, what's not yet seen working, open questions | `docs/STATUS.md` |
| What each system does **now** | `docs/systems/<system>.md` |
| **Why** it's that way | `docs/decisions/` (frozen once decided; indexed in its README) |
| What's next, and what landed when (the build log) | `docs/plans/roadmap.md`, `docs/plans/` |
| Bugs known and not yet fixed | `docs/known-bugs.md` |
| Engine and tool gotchas | `docs/guides/quirks.md` |
| What good looks like, what the project holds | `docs/research/` |

The full list, with each home's headings and entry format, is the project's
`.claude/godot-accel/shape.md`; `tools/dev.sh audit` checks the project against it. A project
that needs a home the kit lacks adds a row there, so it is declared rather than drift.

Everything else points at the home. When a decision changes, Claude greps `docs/` and fixes every
copy in the same change.

**Why:** the same rule in four places drifts into four versions, and a resumed session follows the
stale one. A plan line once overrode a locked standard that way.

**Content stays, structure converges.** Three projects that all ran the kit ended up with three
different layouts, because every way the kit had of handling an existing project kept the
project's own file formats. The shape file and `conform` make the structure checkable, and
`realign` moves a project onto it while keeping every fact the project holds.

## 4. Memory that travels

`.claude/memory/` lives in the repo, so it's on every machine and visible to any agent. CLAUDE.md
imports its index (`@.claude/memory/MEMORY.md`). Only the index loads at start, so any rule that
must never be missed is also copied, in one line, into CLAUDE.md's **Hard rules**. One of them:
Claude asks before looking anywhere outside the project (your home folder, other drives, running
programs).

Claude Code has a memory of its own, kept on one machine and switched on by default. Two memories
drift apart, so the project's settings turn that one off (`"autoMemoryEnabled": false`) and this
folder is the only one.

**Why:** a binding rule kept only in a memory file was seen as one index line and got skipped. A
rule saved to the machine-local memory never reached the second computer.

## 5. Checking before you see anything

<img src="../assets/docs/checks.svg" alt="Five levels of checks, each running less often and looking harder: every edit is formatted and linted; before Claude stops, the stop check asks for the checks; each small step runs its checks and a ten-second headless run; each task runs save-work's gate with a play-test; each milestone gets a fresh reviewer. Then you play it." width="100%">

- After every `.gd` change: `gdformat` + `gdlint` for an editing tool's change, and a failure
  goes straight back to Claude. After a shell command, `gdlint` only, reported without blocking:
  you may have saved in Godot meanwhile, and your files are yours. A command that moved the
  branch (a `git pull`, merge or checkout) brought its files from git, so they aren't checked.
- Before edits: the path guard blocks Godot's cache and generated files for the editing tools,
  and the project's deny rules (`.claude/settings.json`) add a guard-rail for the shell commands
  Claude Code recognises as file reads and writes (redirects, `tee`, `sed`, `cat`). They are not a
  wall: a script, `cp` or Godot itself can still write there. The same settings make every
  commit ask you first.
- Before Claude finishes a turn in which it changed game files: the stop hook asks it to run the
  checks covering them, or to say why they can't run (once per batch of changes).
- After each small step: only the checks covering what changed (`tools/dev.sh check <name>`), and
  `tools/dev.sh run`: the game headless for 600 frames (a few seconds), failing on any error it
  prints. Godot's cache is refreshed only when files changed.
- Per task (`save-work`'s gate): lint, every headless check (`tools/dev.sh check`), a play-test,
  fixes, "To try:" for you, a proposed commit. The smoke check loads every `.gd` script, scene
  (`.tscn`), resource (`.tres`) and shader (`.gdshader`) outside `addons/` (also the ones nothing
  uses yet; C# scripts are not loaded), then plays the main scene for about a second. Any error
  Godot prints fails a check, even when Godot exits as if all is well, and the failure names the
  file it came from. A run where no check ran fails. `check <name>` runs only the named checks,
  without the smoke check. It is a floor, not proof the game is fun or right: that's your play-test.
  Apart from the smoke check, Claude writes the checks itself, and `.claude/rules/checks.md` makes
  it break each new one on purpose once, to prove it can fail.
- At milestones only: the `adversarial-reviewer`, given the intent but never Claude's own
  summary. Obvious fixes happen at once; design questions come to you one at a time.
- `.githooks/` (on once you run `git config core.hooksPath .githooks`): formats and lints the
  staged `.gd` files and scans for secrets at commit time, catching edits made from a shell that
  the editor hooks miss. A file you staged only in part is checked, never reformatted.
  Optional identity checks run only on a machine set up for them (`.githooks/README.md`).
- The `show-work` skill (before Claude shows you a look, a render, a sound or a number): quote the
  check output, review every case first, sort every finding (a measurable defect is fixed before
  you see the work, a matter of taste is yours to call), show it neutrally, **never rate it for
  you, good or bad**, and propose no redo before you have judged the result in front of you.
- Every game run in `tools/dev.sh` gets a throwaway `user://` folder, so a check never touches
  your real saves. This works on Linux only; on Windows and macOS checks still use the real one.

**Why:** in the project the kit grew out of, the user was the QA: defects a check would have
caught reached them round after round. Praising work the user then disliked cost trust. So did
the opposite: twice a measurement failed an asset and Claude proposed replacing it, and both
times the user looked and kept it.

## 6. Tuning, your hand edits and playtests

- Every value you feel (speed, timing, jump height) lives in a `Tuning` Resource you can change
  in the Inspector; each system page says where (`.claude/rules/tuning.md`).
- Uncommitted scene and resource changes are treated as yours: the start-up note lists
  them, and Claude builds on them instead of reverting them.
- "Too floaty" becomes a tuning change before a code change; bundled requests are built one
  piece at a time with a playtest after each; every task ends with what to open and try.
- What the checks can't prove (a look, a feel, a platform call) goes on STATUS's **Not yet seen
  working** list, with what to look at, until you have seen it work.

**Why:** in another project Claude overwrote values the owner had tuned by hand, and Godot's
habit of saving only non-default values hid it: a new script default lost silently to the old
preset.

## 7. Saving

- **Task save** (after each finished task, "save work"): tick the plan, run the gate, scan for
  secrets, commit **on your yes**, staged file by file, push if you agreed to that.
- **Session save** ("wrap up", "switching machines"): the task save plus STATUS, `trim-context`,
  and a check that another agent or machine could pick up from the repo alone.
- **Quick save** ("running out of usage"): STATUS Next and a work-in-progress commit, nothing else.
- Every save ends with **"Safe to /clear: yes"** or **"no, because…"**.
- A save is not a release: the game's version number changes only when you say this is a release,
  and Claude asks which number.

**Why:** updating STATUS after every task made half the commits bookkeeping; once per session is
enough. Staging by path stops one session committing another's half-done work.

## 8. Learning

At session end `trim-context` lists what went wrong or cost a lot and sends each lesson to exactly
one home (memory, a rule, `quirks.md`, or, if it already happened twice, a check or a hook). It
then trims every always-read file to its character budget (`.claude/budgets.md`) and lists dead
paths (`tools/dev.sh stale`).

`tools/dev.sh budget` checks the budgets and the 400-character line limit; every save runs it,
and the start-up note warns when STATUS is over. An addition that takes a file near its
budget trims it back to 90% in the same edit, by moving or deleting whole lines, never by
squeezing words.

**Why:** every always-read character is paid for in every session. Budgets counted in lines were
gamed by 3,000-character lines; characters can't be. And a budget nothing checks is ignored:
another project's status file grew to 875 lines of dated session notes, its first table cell one
paragraph of several hundred words, while its CLAUDE.md said "keep it to a few lines".

## 9. Keeping the project tidy

`project-audit` (type `/godot-accel:project-audit`) is a health check for the whole project.
`tools/dev.sh audit` finds the mechanical
drift: files not in git, code outside the folders CLAUDE.md names, scripts and scenes nothing
uses, scripts over 300 lines (tool scripts over 1,000), `.uid` files whose script is gone, scenes
a hand edit broke, finished plans not archived, dead paths in the docs, and docs out of their
homes. The skill reads it, then judges what a script can't: duplicated logic, system
pages that disagree with the code, rules that clash, token cost. It writes a ranked report in
plain words and asks about each fix. Run it at the end of a milestone, or whenever the project
feels messy or sessions feel slow.

**Why:** across many sessions and cleared contexts, Claude puts things in slightly different
places each time. Small drift is cheap to fix when it is listed; left alone, it becomes a project
nobody can find their way around.

## 10. Working beside other sessions and agents

- The inbox (`inbox/`) is your drop box between sessions: packs, notes, handovers.
- A canon session (optional) owns `docs/canon/`; build sessions send request files instead of
  editing the bible, so two sessions never overwrite each other.
- `AGENTS.md` lets any other AI tool or developer pick the project up: the read order and the
  per-task loop.
- A session that works in a git worktree (the desktop app can start one per session) gets the
  kit's hooks for that worktree: its files are guarded, its checks are asked for, and its own
  notes are in its start-up note. The main checkout is left alone.
- The `parallel-work` skill (before Claude starts helper agents or long jobs): each helper agent's
  brief names the files it owns and the ones it must not touch, and its own log names; work an agent
  reports done is checked before you hear it's done; heavy builds take turns; long work sends news
  at each milestone; and either you or Claude runs a command, never both.

## 11. Feeding back to the kit

`harvest-learnings` compares your project's rules and docs with the kit's templates and drafts
GitHub issues for what any project would benefit from, with your game's content stripped out.
