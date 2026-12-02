<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/readme/hero-dark.svg">
  <img src="assets/readme/hero.svg" alt="Godot Noob Accelerator. A Claude Code plugin for Godot 4. Claude Code builds your game; the kit keeps it careful." width="100%">
</picture>

[![Latest release](https://img.shields.io/github/v/release/dawnmaster1337/godot-noob-accelerator?label=release&color=d97757&cacheSeconds=3600)](https://github.com/dawnmaster1337/godot-noob-accelerator/releases)
[![Tests](https://img.shields.io/github/actions/workflow/status/dawnmaster1337/godot-noob-accelerator/tests.yml?branch=main&label=tests)](https://github.com/dawnmaster1337/godot-noob-accelerator/actions/workflows/tests.yml)
[![Godot 4](https://img.shields.io/badge/Godot-4.x-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)
[![Licence: MIT](https://img.shields.io/badge/licence-MIT-5cc8a8)](LICENSE)

**Claude Code can build a Godot game for you. Left alone, it forgets where you were, says "done"
before anything ran, and can quietly undo what you tuned. This kit fixes that, mostly with hooks
and checks rather than more instructions.**

<a href="docs/beginners-guide.md"><img src="assets/readme/btn-beginner.svg" alt="New to all of this? Start the beginner's guide" width="400"></a>
<a href="#install"><img src="assets/readme/btn-quickstart.svg" alt="Already use Claude Code? 5-minute quick start" width="400"></a>

</div>

## What changes

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/readme/fixes-dark.svg">
  <img src="assets/readme/fixes.svg" alt="Six rows. Forgets where you stopped: the kit reads its notes first, on any computer (notes in git). Says it works without running anything: it can't finish until the checks have run (a hook). Trusts Godot, which exits OK while printing errors: the check reads Godot's log and any error fails it (a check). Edits engine files and leaves code unformatted: engine files are blocked and every edit is linted (a hook). Commits whatever, whenever: commits only when you say yes (a setting). Undoes values you tuned by hand: treats your edits as yours and asks first (an instruction). Hooks, checks and settings are enforced; an instruction can still be missed." width="100%">
</picture>

## A session

You type a few words. Claude asks one question at a time, each with a suggestion; type **APR**
("as per recommendation") to take it.

<p align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/readme/session-dark.svg">
  <img src="assets/readme/session.svg" alt="A chat. You type resume; Claude says it got two changes from your laptop and asks one question with a recommended answer. You type APR; it builds it, reports 4 checks passed and says what to try. You say it feels floaty; it changes one setting, not code. You say save work; it asks before committing." width="560">
</picture>
<br><sub>A drawing of a typical session, not a recording.</sub>
</p>

| You say | Claude… |
|---|---|
| **resume** | fetches, reads where you stopped, proposes one task |
| **I want to add…** | asks a few questions, writes a short plan, waits for your OK |
| **feels too slow** | changes a tuning value you can see, not the code |
| **save work** | runs every check, then commits only on your yes |

## Proof, not promises

Godot exits 0 even when the game is broken. Here a script looks for a node that isn't there:

```console
$ godot --headless --path . --quit-after 60 > /dev/null 2>&1; echo "exit code: $?"
exit code: 0

$ tools/dev.sh check
FAIL tests/smoke_check.tscn (exit 0, Godot printed errors)
while playing the main scene:
ERROR: Node not found: "HealthBar" (relative to "/root/Main").
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/readme/numbers-dark.svg">
  <img src="assets/readme/numbers.svg" alt="About 3,000 tokens added to each session. More than 170 tests on a real Godot on every push. MIT licence: plain Markdown and bash in your repo, free." width="100%">
</picture>

<details>
<summary><b>For the sceptical: what is enforced, what is only asked, what it costs</b></summary>
<br>

| Behaviour | Held by | Can Claude skip it? |
|---|---|---|
| Run the checks before finishing a turn that changed game files | Stop hook | No (it blocks once per batch of changes) |
| Engine-owned files (`.godot/`, `*.import`, `*.uid`) and third-party `addons/` | PreToolUse hook + deny rules | No (for Claude's edit tools) |
| Format and lint every GDScript edit | PostToolUse hook + pre-commit | No |
| Commit only on your yes; no `reset --hard`, `clean`, `add -A` | Permission ask and deny rules | No |
| A check fails on any error Godot prints | `tools/dev.sh check` | No |
| Session start: uncommitted edits, what's next, tool health | SessionStart hook | No (facts, no commands) |
| One question at a time; never rate your work; your edits are yours | Instructions (`CLAUDE.md`, one rule file) | Yes: it's a prompt |

- **Context cost.** A new project loads about 7,000 characters every session (CLAUDE.md and one
  rule file); the plugin adds about 1,000 tokens of skill descriptions. Everything else loads on
  demand: path-scoped rules when Claude touches matching files, skills when they run. A test fails
  the build if the always-loaded templates pass 9,000 characters.
- **What a pass means.** Every script, scene, resource and shader loads, and the main scene runs
  for a second without an error. Not that the game is fun or finished: that's your playtest.
- **What's measured.** The tests prove the machinery works on a real Godot 4.7.2 (and 4.8-rc).
  Nobody has measured whether games come out better than with plain Claude Code.
- **What it isn't.** Not Godot know-how (pair it with
  [GodotPrompter](https://github.com/jame581/GodotPrompter)). Not a framework: plain Markdown
  notes and one bash script in your repo. Uninstall the plugin and the notes stay readable.
- **Network.** The kit calls nothing of its own; `resume` runs `git fetch` and asks before
  pulling. The optional `godot-sourcing` plugin talks to a free
  third-party asset search ([3D Asset Server](https://3d.shep.bot/docs),
  [privacy](https://3d.shep.bot/privacy)) when installed.
- **Tested on** Linux. Windows and macOS should work; nobody has run the whole kit there yet.

</details>

## Is it for you?

| | |
|---|---|
| ✅ **Never written code** | Made for you: the [beginner's guide](docs/beginners-guide.md) goes from nothing installed to something moving, in about an hour |
| ✅ **A game you'll work on for weeks** | That's where it pays off: notes, checks and decisions survive every session and machine |
| 🟡 **A weekend jam** | Plain Claude Code is enough |
| 🟡 **A seasoned developer** | Take the parts you like: [every rule can be changed](docs/customising.md) or turned off |

## Install

You need Godot 4, git and Claude Code. Start Claude Code **in your game's folder** (the one with
`project.godot`), then run these one at a time:

```
/plugin marketplace add dawnmaster1337/godot-noob-accelerator
```

```
/plugin install godot-accel@godot-accel
```

Pick **this repository (project scope)** when asked. Restart Claude Code in the same folder, then:

```
/godot-accel:bootstrap
```

It asks a few questions (**APR** takes its suggestion) and writes 13 files you'll see and 21
hidden ones. A game that already has its own notes: `/godot-accel:realign` moves them into place
and keeps every fact.

<details>
<summary><b>Optional extras, updating, test branches</b></summary>
<br>

- **Find or build** (`godot-sourcing`): before Claude makes a shader, model, texture or addon, it
  asks whether you want a free, licence-checked ready-made one or one built here.
  `/plugin install godot-sourcing@godot-accel`.
- **Updating:** `/plugin marketplace update godot-accel`, then `/plugin` → godot-accel → update,
  then a new session, then say **update the kit** in your project. From 0.6 it walks you through
  the 0.7 slim-down one file at a time, keeps every line your project wrote, and ends in one
  commit you can revert.
- **A test branch:** add `"ref": "<branch>"` to the `godot-accel` entry's `source` under
  `extraKnownMarketplaces` in `~/.claude/settings.json`, then
  `claude plugin marketplace add 'dawnmaster1337/godot-noob-accelerator#<branch>'` and
  `claude plugin update godot-accel@godot-accel`. Don't run `marketplace remove`: it uninstalls
  the kit.

</details>

## Guides

[Beginner's guide](docs/beginners-guide.md) · [How it works](docs/how-it-works.md) ·
[Every file](docs/structure.md) · [Make it yours](docs/customising.md) ·
[Companions](docs/companions.md) · [Changelog](CHANGELOG.md) · [Contributing](CONTRIBUTING.md)

Got stuck? [Open an issue](https://github.com/dawnmaster1337/godot-noob-accelerator/issues/new/choose),
even if it's just "I gave up at step 2". Your project learned something?
`/godot-accel:harvest-learnings` drafts feedback with your game's details removed.

<sub>Made by a beginner, for beginners: it works for our own games and might not for yours.
[MIT licence](LICENSE). Pip and the artwork are drawn by `assets/src/make_art.py`, under the same
licence. Not affiliated with or endorsed by the Godot Foundation or Anthropic.</sub>
