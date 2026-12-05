# Structure: every file bootstrap writes, and why

<img src="../assets/docs/tree.svg" alt="A file tree of a game with the kit. Claude reads CLAUDE.md, .claude/rules/ and .claude/memory/. You read docs/STATUS.md, docs/plans/, docs/decisions/, docs/known-bugs.md, docs/guides/start-here.md and use inbox/. tools/dev.sh, tests/ and .githooks/ run on their own." width="100%">

Bootstrap writes the **setup** files: about 13 you'll see and about 20 in hidden folders. The
**first use** files stay in the kit until your game needs them (the first decision, the first
system page, another agent joining); then the step that needs one copies it from the kit's
templates. The shape (`.claude/godot-accel/shape.md`) marks each home setup or first use, and
`tools/dev.sh audit` only asks for a first-use home once it exists.

To see these files filled in, a few sessions into a made-up game, look at
[`examples/minimal-game/`](../examples/minimal-game/).

Bootstrap never overwrites: for a file you already have it shows the difference and asks (keep
yours, append a delimited section, or replace on your word). "Optional" files are written only
when you pick them.

## Project root

| File | Made | Why it exists |
|---|---|---|
| `CLAUDE.md` | setup | Claude's instructions, loaded every session: pitch and pillars, where each kind of fact lives, the **Hard rules**, workflow, commands. Under 200 lines |
| `AGENTS.md` | first use | The read order and per-task loop for any other AI agent or developer |
| `.gitignore`, `.gitattributes` | setup | Appended in a `>>> godot-accel >>>` block: Godot's cache, exports, secrets, local Claude settings, the inbox; LF line endings, LFS lines commented out |
| `gdlintrc` | setup | gdlint's settings (GDScript projects): leaves an unused parameter to Godot's own warning, so a script made from Godot's template passes lint |
| `project.godot` | setup | One line added for GDScript: `untyped_declaration` set to error, so the typing rule is checked by Godot. Code without types (as in many tutorials) then fails until it gets them |

## `.claude/`

A rule without `paths:` loads in every session; one with `paths:` loads only when Claude touches
a matching file.

| File | Made | Why |
|---|---|---|
| `rules/working-with-user.md` | setup | The one rule file that loads in every session: how Claude talks with you (one question at a time, each with a recommendation you can take with APR), takes feel feedback to tuning first, and tells you what to open and try |
| `rules/docs.md` (`paths: docs/**` …) | setup | How the notes are written: one home per fact, plain words, and every copy fixed when something changes |
| `rules/scenes.md` (`paths: *.tscn, *.tres, **/project.godot`) | setup | Godot's own files: which ones Claude never edits by hand, and how a script moves or goes with its `.uid` |
| `rules/tuning.md` (`paths: *.tres, *.tscn, tuning scripts`) | setup | Values you feel (speed, jump height) live in `Tuning` resources you can change in the Inspector; a value you set by hand is never changed without asking |
| `rules/checks.md` (`paths: tests/**, tools/**`) | setup | How a check is written: broken once on purpose to prove it can fail, kept off your real saves, and naming the tools it needs |
| `rules/gdscript.md` / `csharp.md` (`paths: *.gd` / `*.cs`) | setup | Language rules, loaded only when Claude touches those files |
| `rules/godot-mcp.md` *(optional)* | setup | "Never work blind" when an editor MCP server is used |
| `memory/MEMORY.md`, `memory/README.md` | setup | The project's memory index (imported by CLAUDE.md, so it loads on every machine with nothing to set) and its format |
| `budgets.md` | setup | Character budgets. A commit is refused only for a file read every session that is over; the rest are a warning |
| `godot-accel/shape.md` | setup | **The project's shape:** each home's path, kind (live, plan, history), headings, entry format, and whether bootstrap makes it or it waits for first use. Add a row for a home of your own |
| `godot-accel/kit-version` | setup | The kit version the project was set up or last updated with; `update` and the start-up note compare it with the plugin |
| `protected-paths.txt` | setup | Extra paths the editing-tool guard blocks (`addons/*` …), with `!` exceptions |
| `settings.json` | setup | The suggested permissions merged in on your yes: **ask** before every commit (and push, unless Claude pushes for you); **allow** without asking `tools/dev.sh`, `gdlint`, `gdformat`, the headless checks and read-only git; **deny** `rm -rf`, `sudo`, `git reset --hard`, `git clean`, `git add -A`, `git add .`, `git commit -a` and force pushes; **deny** reading secrets and any write to Godot's cache, `.import` and `.uid` files, by the editing tools, with a guard-rail for the shell commands Claude Code recognises as file writes; Claude Code's machine-local auto memory off, so `.claude/memory/` is the only one; new worktrees start from your local commits |
| `reminder.md` | first use | Rules you've had to say twice, repeated to Claude with every message you send (kept short: its budget is in `budgets.md`) |
| `start-guard.md` | first use | A short standing reminder shown at every session start (setup when standards are picked) |
| `agents/playtester.md` *(optional)* | setup | Drives the game through your editor MCP; never edits |

## `docs/`

| File | Made | Why |
|---|---|---|
| `STATUS.md` | setup | Where work stopped, **Next**, what is not yet seen working, the only open-questions list. Read first on resume; under its budget; no session logs |
| `known-bugs.md` | setup | Bugs known and not yet fixed (repro, expected, actual), and the last 20 fixed with their cause |
| `plans/roadmap.md` | setup | The milestones and the build log (ticked tasks carry their date) |
| `.gdignore` | setup | Godot skips the folder: notes and screenshots never get imported |
| `guides/start-here.md` | setup | Your one-page daily routine |
| `guides/between-sessions.md` | setup | What you can do while Claude isn't running: inbox drops, note shapes |
| `guides/setup-new-machine.md` | setup | Install (with a no-password route), clone, hooks path, the daily routine across machines |
| `guides/quirks.md` | setup | Engine and tool gotchas, one line each, seeded with ones verified on Godot 4.7 |
| `plans/<date>-<topic>.md` | first use | A feature's plan (Done =, design, ticked tasks), from `plan-feature` |
| `decisions/README.md`, `<date>-<topic>.md` | first use | Index of decisions with status, and one record per topic (your answers, rejected options) |
| `systems/<system>.md` | first use | "What is true now" page per system, with its checks, sources and doc-vs-code mismatches |
| `research/README.md` | first use | What good looks like (notes on reference works) and what the project already holds; named in every plan and subagent brief once it exists |
| `reviews/`, `archive/` | first use | Where audit reports, finished plans and retired docs go |
| `canon/` *(optional)* | setup | `bible.md`, `README.md` (who owns it), `requests/_template.md` |
| `standards.md` *(optional)* | setup | Row-by-row standards with status (locked, proved, proposed, open, later) |
| `production/manifest.md` *(optional)* | setup | Every asset the game needs and where it stands |

## Other folders

| File | Made | Why |
|---|---|---|
| `inbox/README.md`, `inbox/.gdignore` | setup | The drop box; Godot ignores it, git tracks only the README |
| `tools/dev.sh` | setup | `check` (refresh when files changed, then every or the named headless checks, GUT or gdUnit4 too; fails when nothing ran), `run` (the game headless for 600 frames, a few seconds), `refresh`, `lint`, `budget`, and `audit` (dead paths in the docs, docs off the shape, unused or stray files). On Linux every game run gets a throwaway `user://` folder, so checks never touch your real saves |
| `tests/smoke_check.gd`, `.tscn` | setup | Loads every `.gd`, `.tscn`, `.tres` and `.gdshader` file outside `addons/` (not C# scripts), then plays the main scene for a second; any error Godot prints fails it (a missing node, a failed load, a shader that doesn't compile, `push_error`), named by file. The pattern each system's own check copies; an error a check expects on purpose goes in `tests/expected_errors.txt` |
| `.githooks/` | setup | Do nothing until `git config core.hooksPath .githooks` (per clone). `pre-commit`: lint, format, no `.godot/`, `.env` or key-shaped strings, budgets. `pre-push`: hands over to git-lfs. Optional identity checks (commit email, real-name strings) run only on a machine with `~/.config/identity-guard/`; everywhere else they do nothing (`.githooks/README.md`) |

## In the plugin (not copied; updated with the plugin)

Skills (`resume`, `plan-feature`, `save-work`, `show-work`, `parallel-work`, `paid-tools`,
`trim-context`, `canon-check`, `update`, and the ones you type: `bootstrap`, `realign`,
`project-audit`, `harvest-learnings`), agents (`adversarial-reviewer`, `design-reviewer`) and six
hooks: the start-up note at session start (`session-start.sh`), a per-message reminder of rules you
had to repeat (`prompt-reminder.sh`), a guard on Godot's own files for the editing tools
(`guard-paths.sh`), a time stamp before each shell command (`shell-stamp.sh`) so that
`gd-format-lint.sh` can format and lint `.gd` files after an edit and lint the ones a command
changed, and a stop check that asks for the headless checks after game files changed
(`stop-check.sh`). Project-specific steps for a kit skill go in `.claude/godot-accel/<skill>.md`
(`docs/customising.md`).