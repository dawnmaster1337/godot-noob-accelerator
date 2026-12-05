# Lily Hop

A one-screen arcade game: a frog hops across lily pads that sink a moment after it lands.

Built in **Godot 4.7 with GDScript**. Current goal: a playable prototype.

## Pillars

Every design decision is checked against these.

1. One button, real decisions: when to hop matters more than where.
2. Every sink is readable before it happens.

## How this project is run

Each kind of fact has **one home**; everything else points at it (the full list:
`.claude/godot-accel/shape.md`).

| What | Where |
|---|---|
| Where work stopped, what's next, open questions | `docs/STATUS.md` (read it first when resuming) |
| The build order and log; feature plans | `docs/plans/roadmap.md`; `docs/plans/YYYY-MM-DD-<topic>.md` |
| What each system does now | `docs/systems/<system>.md` |
| Why it is that way | `docs/decisions/` (read before changing a system; never contradict one silently) |
| Engine and tool quirks | `docs/guides/quirks.md` (read before debugging) |
| Known bugs | `docs/known-bugs.md` (check before fixing a bug; update it with the fix) |
| Rules for code, scenes, docs and the user | `.claude/rules/` |
| The user's guides | `docs/guides/start-here.md`, `docs/guides/between-sessions.md` |

Working rules learned from the user (one file each, format in `.claude/memory/README.md`):

@.claude/memory/MEMORY.md

## Hard rules

- **Commit only on the user's yes**, staged by path (never `git add -A` or `git add .`); then
  `git push`.
- **Never claim something works without running it:** run the checks for what you touched
  before the user sees anything, and quote what they said.
- **One question at a time**, each with a recommendation the user can take with "APR".
- **The user's hand edits are theirs:** never revert an uncommitted `.tres`, `.tscn` or tuning
  change you didn't make; build on it, and ask before changing a value they set.
- **Never paste or write API keys or tokens**; key commands go in a normal terminal.
- **Ask before looking outside the project** (other drives, the home folder, servers, running
  processes); a yes covers that one look.
- **Hop timing values live in `resources/hop_tuning.tres`**, never in code (user, session 2).

## Workflow

1. **New system → `plan-feature` first:** the user's OK before code.
2. **Small steps.** After each: `tools/dev.sh check <name>` for what you touched, one bounded
   headless run of the game (`tools/dev.sh run`), reading its output; fix every error. A check
   asserts the thing is used, not only that it is right.
3. **Save after every finished task** (`save-work`); never end a session with work unsaid.

The kit's skills (`godot-accel:<name>`). Run one even when your skill list shows it without a
description.

| When | Skill |
|---|---|
| "resume", "continue", "what's next" | `resume` |
| something new: "I want to add…", "how should X work" | `plan-feature` |
| "save", "commit", "is it ready?" · "wrap up" · "running out of usage" | `save-work` |
| before showing a look, render, asset, sound, UI change or measurement | `show-work` |
| before starting subagents, worktrees or long background jobs | `parallel-work` |
| "trim", "lessons", worried about tokens | `trim-context` |
| "update the kit" | `update` |
| needs art, a model, a sound, a shader or an addon | `godot-sourcing:find-assets`, if installed |

"Audit the project": the user types `/godot-accel:project-audit`.

## Commands

- `tools/dev.sh check [name…]` — the headless checks in `tests/` (all, or those named). The
  smoke check loads every script, scene, resource and shader and plays the main scene.
- `tools/dev.sh run [scene]` — the game (or one scene) headless for about ten seconds, its errors.
- `tools/dev.sh lint` — gdlint + gdformat on changed `.gd` files.
- `tools/dev.sh budget` — files over their `.claude/budgets.md` budget.
- `tools/dev.sh audit` — dead paths in docs, docs off the shape, unused or stray files.
- `tools/dev.sh check <name>` runs one check (`tests/<name>_check.tscn`)
- `godot --path . -e` opens the editor; `godot --path .` runs the game in a window (for the user).

## Project layout and engine settings

`scenes/` (main, frog, pad) · `scripts/` · `resources/` (tuning) · `tests/*_check.tscn` ·
`tools/` (`dev.sh`) · `docs/` · `inbox/`. 320×180 viewport, `viewport` stretch, integer scale,
Compatibility renderer. No autoloads yet.
