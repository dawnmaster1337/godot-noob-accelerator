<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/readme/hero-dark.svg">
  <img src="assets/readme/hero.svg" alt="Godot Noob Accelerator. Make a Godot game with Claude Code, without the mess. Pip, a round robot holding a game controller, stands beside the title." width="100%">
</picture>

[![Latest release](https://img.shields.io/github/v/release/dawnmaster1337/godot-noob-accelerator?label=release&color=d97757&cacheSeconds=3600)](https://github.com/dawnmaster1337/godot-noob-accelerator/releases)
[![Tests](https://github.com/dawnmaster1337/godot-noob-accelerator/actions/workflows/tests.yml/badge.svg?branch=main)](https://github.com/dawnmaster1337/godot-noob-accelerator/actions/workflows/tests.yml)
[![Tested on Godot 4.7](https://img.shields.io/badge/tested%20on-Godot%204.7-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)
[![Claude Code plugin](https://img.shields.io/badge/Claude%20Code-plugin-d97757)](https://code.claude.com/docs)
[![Licence: MIT](https://img.shields.io/badge/licence-MIT-5cc8a8)](LICENSE)

**A free Claude Code plugin for making a Godot 4 game over weeks, not an afternoon. It gives
Claude notes to read at the start of every session, checks to run before it shows you anything,
and the habit of asking before it commits.**

<a href="docs/beginners-guide.md"><img src="assets/readme/btn-beginner.svg" alt="New to all of this? Start the beginner's guide" width="400"></a>
<a href="#install"><img src="assets/readme/btn-quickstart.svg" alt="Already use Claude Code? 5-minute quick start" width="400"></a>

</div>

## What it does

You describe what you want in plain words. Claude writes the code, keeps the notes and runs the
checks. You play the game and decide. You don't need to know how to code.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/readme/promises-dark.svg">
  <img src="assets/readme/promises.svg" alt="Three habits: it remembers where you stopped, it checks first before you see it, it asks first before it saves." width="100%">
</picture>

- **It writes things down.** Where you stopped, what's next and what you decided are kept in
  plain files in your game's git repository. Claude reads them at the start of every session, on
  any computer.
- **It checks before you see anything.** Godot can report success while your game prints errors.
  The kit's checks read what Godot printed, and Claude quotes what they said. A pass means the
  game loads and starts without errors, not that it is fun or right: that's still your play-test.
- **It asks first:** before every commit, before changing a value you tuned by hand, and before
  looking outside your game's folder. Claude Code's permission settings enforce the first; the
  other two are rules Claude is told to follow, not locks.

## How a session goes

Say **resume** to start: Claude checks for work pushed from your other computers (and asks before
pulling it), reads where you stopped, and suggests one task. A new feature gets a few questions,
one at a time, each with a recommendation (type **APR**, "as per recommendation", to take it),
then a short plan for your OK before any code. When you like the result, say **save work**:
Claude runs every check, then asks before it commits. Say **wrap up** at the end of the day.

## What it installs, runs and costs

| | |
|---|---|
| **Files it adds** | About 13 you'll see (notes, a check script, a smoke test, lint settings) and about 20 in hidden folders (Claude's rules, git hooks). More appear when your game needs them. [Every file](docs/structure.md) |
| **Files it changes** | Each on your yes: appends to `.gitignore` and `.gitattributes`; merges permissions into `.claude/settings.json`; turns on its git hooks (`git config core.hooksPath .githooks`); in a GDScript project, makes an untyped variable an error in `project.godot` (so code pasted without types, as in many tutorials, fails until it gets them) |
| **Runs on its own** | Six hooks: a start-up note when a session starts; a reminder of rules you've had to repeat, with each message; a block on edits to Godot's own files (`.godot/`, `.import`, `.uid`); after each edit to a `.gd` file, `gdformat` (it rewrites the file's formatting) and `gdlint`; a lint of `.gd` files a shell command changed (reported, never blocking); and a nudge to run the checks before Claude finishes. Installed for one project, they run only there. [How it works](docs/how-it-works.md) |
| **Context it uses** | About 9,000 characters (roughly 2,300 tokens) of notes, one rule file and skill descriptions at the start of every session, measured on a fresh project. Up to 10,000 more load when Claude works on scripts, scenes, docs or tests, and a skill's steps load only when it runs. Size budgets, checked on every save, stop the notes growing |
| **Permissions** | Claude Code asks before every commit and push. It runs these without asking: `tools/dev.sh`, `gdlint`, `gdformat`, headless Godot checks, and read-only git (`status`, `diff`, `log`, `fetch`). It refuses `rm -rf`, `sudo`, `git reset --hard`, `git clean`, `git add -A` and `git add .`, force pushes, and reading `.env` files. [The full list](plugins/godot-accel/skills/bootstrap/templates/dot-claude/settings.suggested.json) |
| **Network** | The kit connects to nothing of its own: `resume` runs `git fetch` and asks before pulling. The optional `godot-sourcing` plugin ([below](#find-or-build-your-call)) connects each session to a free third-party asset search, the [3D Asset Server](https://3d.shep.bot/docs) (no account; [its privacy policy](https://3d.shep.bot/privacy)); it receives your search words only when you choose to find something |
| **Tested on** | Linux, Godot 4.7.2. Every push runs the kit's [test suite](tests/run.sh) against real Godot, GUT and gdUnit4 (and against Godot 4.8 release candidates, allowed to fail). Windows and macOS should work; nobody has run the whole kit there yet. The throwaway save folder that keeps checks off your real saves works on Linux only |
| **What's proven** | That the kit's scripts, hooks and checks do what they say: the test suite. That Claude follows the kit's rules: not measured on this version (the few behaviour tests from November 2026 ran once each, on an older version). That games come out better than with plain Claude Code: nobody has measured |
| **Cost** | The kit is free. Claude Code needs a paid Claude plan |
| **Removing it** | [Turn parts off, or remove it](docs/customising.md#remove-the-kit) |

## Is it for you?

| | |
|---|---|
| **Never written code** | Yes. The [beginner's guide](docs/beginners-guide.md) takes about an hour and a half, from nothing installed to a character moving on screen. On Windows and macOS, expect to hit something nobody has tested yet |
| **Made a few things** | Yes. [Install](#install) in five minutes, then say **resume** each session |
| **A game you'll finish this weekend** | Probably not worth it: the notes and checks pay off over weeks. A small first game you'll keep working on does count |
| **A seasoned developer** | Maybe. It asks a lot of questions, and some context. Its rules are plain files you can change or delete ([make it yours](docs/customising.md)) |

We're beginners too: this is how we keep Claude Code careful on our own games, shared in case it
helps you.

## Find or build: your call

An optional second plugin, `godot-sourcing`: `/plugin install godot-sourcing@godot-accel`.
Before Claude makes a model, a shader, a texture, a sky or an addon, it asks: find a ready-made
one, or build it here? It recommends neither. **Find** shows up to five free options you may use
in a game you sell, each with its licence, waits for your pick and records the credit (an addon is
code that runs inside the Godot editor, so Claude reads it first). **Build** means Claude writes
it in your project: code, a shader, or a model made of simple shapes.

## Install

**First time?** Follow the **[beginner's guide](docs/beginners-guide.md)**.

**Already set up?** You need Godot 4, git and Claude Code, and the `godot` command working in a
terminal (the checks need it).

1. Start Claude Code **in your game's folder**, the one with `project.godot`.
2. Add the kit. Run these one at a time:

   ```
   /plugin marketplace add dawnmaster1337/godot-noob-accelerator
   ```

   ```
   /plugin install godot-accel@godot-accel
   ```

   When it asks where, pick **this repository (project scope)**, so the kit loads only in this
   game.
3. Restart Claude Code in the same folder, then set the project up:

   ```
   /godot-accel:bootstrap
   ```

   It asks a few questions, shows the files it will write, and waits for your yes.

> [!TIP]
> **Already started a game with its own notes?** Type `/godot-accel:realign` instead. It moves
> them into the kit's places and keeps everything.

## Guides

| Guide | What's in it |
|---|---|
| [Beginner's guide](docs/beginners-guide.md) | From nothing installed to a moving character, step by step |
| [How it works](docs/how-it-works.md) | What Claude does each session, what runs on its own, and the failure behind each rule |
| [Every file](docs/structure.md) | What the kit adds to your project, and why |
| [Make it yours](docs/customising.md) | Change rules, add steps, turn things off, remove the kit |
| [Companions](docs/companions.md) | Other plugins that work well beside it, like GodotPrompter for Godot know-how |
| [Example notes](examples/minimal-game/) | What the kit's files look like a few sessions into a made-up game |

## Tell us how it went

Especially if you got stuck: that's the most useful thing we can hear.
[Open an issue](https://github.com/dawnmaster1337/godot-noob-accelerator/issues/new/choose), even
if it's just "I gave up at step 2". Your project learned something? Type
`/godot-accel:harvest-learnings` and it drafts feedback with your game's details removed.

<details>
<summary><b>Updating, trying a test branch, contributing</b></summary>
<br>

- **Updating:** run `/plugin marketplace update godot-accel`, then `/plugin` → godot-accel →
  update, and start a new session. Then say **update the kit** in your project: from 0.6 it walks
  you through the 0.7 slim-down one file at a time, keeps every line your project wrote, and ends
  in one commit you can revert. Still the old version? Run the marketplace update again: it can
  reuse a stale copy.
- **Trying a test branch:** in `~/.claude/settings.json` (and the project's
  `.claude/settings.json`, if it lists the kit), add `"ref": "<branch>"` to the `godot-accel`
  entry's `source` under `extraKnownMarketplaces`. Then run
  `claude plugin marketplace add 'dawnmaster1337/godot-noob-accelerator#<branch>'` and
  `claude plugin update godot-accel@godot-accel`. Remove the `ref` to go back. Don't run
  `claude plugin marketplace remove`: it uninstalls the kit and rewrites the project's settings.
- [Contributing](CONTRIBUTING.md) · [Changelog](CHANGELOG.md)

</details>

<sub>[MIT licence](LICENSE). Pip the robot and the artwork in `assets/` are part of this repo,
under the same licence, and drawn by `assets/src/make_art.py`. Not affiliated with or endorsed by
the Godot Foundation or Anthropic.</sub>
