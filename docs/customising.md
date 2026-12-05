# Customising

Everything bootstrap writes is yours: edit it freely. The plugin's skills, agents and hooks update
with the plugin, so change their behaviour through your project files rather than editing the
plugin.

## Add your own steps to a kit skill

Don't copy a kit skill into `.claude/skills/` to change it: the copy stops getting kit updates,
and both versions show up in the skill list. Instead write the extra steps in
`.claude/godot-accel/<skill>.md`; the skill reads that file and runs its steps at a fixed point:

| File | Its steps run |
|---|---|
| `.claude/godot-accel/resume.md` | before the report |
| `.claude/godot-accel/save-work.md` | before the commit |
| `.claude/godot-accel/show-work.md`, `parallel-work.md`, `paid-tools.md` | read by that skill whenever it runs: your own bullets for showing work, agents or paid calls |
| `.claude/godot-accel/trim-context.md` | after the stale-paths step |

```markdown
- If `data/levels/` changed, run `tools/dev.sh check levels` too.
- Run `python3 tools/export_items.py` and commit the regenerated `docs/items.md`.
```

*(An example: the second step is a script of your own. Plain steps, one per line; the skill
quotes them.)* `project-audit` reports a
project skill that shadows a kit skill.

## Keep `tools/dev.sh`

The kit's skills call `tools/dev.sh <verb>` by that name. If your project's entry point is called
something else, keep a `tools/dev.sh` that hands over to it (`exec tools/run.sh "$@"`). Without
it, `trim-context` says its checks did not run rather than passing quietly.

## Change a rule

Edit the file in `.claude/rules/`. To make a rule load only for some files, give it `paths:`:

```markdown
---
paths:
  - "scenes/levels/**/*.tscn"
---

# Level rules
- Every level has a `SpawnPoint` node.
```

A rule that must never be missed: add one line to CLAUDE.md "Hard rules" too.

## Change lint rules

Edit `gdlintrc` in the project root. Its `disable:` list turns gdlint rules off for the editing
hooks, the pre-commit hook and `tools/dev.sh lint` alike. The kit turns off `unused-argument`,
because Godot already warns about an unused parameter and its own script template has one.

## Protect more paths

Godot's own files (`.godot/`, `*.import`, `*.uid`) and secrets are guarded by the path guard
(editing tools) and by deny rules in `.claude/settings.json` (the shell commands Claude Code
recognises as file reads and writes; a guard-rail, not a wall). For third-party folders, add globs to
`.claude/protected-paths.txt` (one per line): the guard stops Claude's editing tools there, while
copying a new pack in with a shell command still works. `!` before a glob makes an exception,
for your own editor plugin for example:

```
addons/*
!addons/my_tools/*
assets/third_party/*
```

## Add a standing guard

Write two or three lines in `.claude/start-guard.md`: the one thing Claude must remember at the
start of every session (for example "read `docs/standards.md` before any visual work"). It is shown
after every start, `/clear` and compaction.

## Change budgets

Edit `.claude/budgets.md`. `trim-context` reads the table as written.

## Write a content recipe skill

Repeated content work (a level, an enemy, an NPC, a quest) is worth a project skill in
`.claude/skills/<name>/SKILL.md`. The shape that worked:

```markdown
---
name: new-enemy
description: Add an enemy end to end, from a short interview to a placed, tested enemy. Use for
  "add an enemy that…", "make a monster…".
argument-hint: "[the enemy and where it appears]"
---

Request: $ARGUMENTS

Read: `docs/systems/combat.md`.

1. **Interview** (one question at a time, a recommendation each): concept, moves, where it appears.
   The user approves the concept before anything is built.
2. **Data:** `resources/enemies/<id>.tres` (Resource, not code).
3. **Place** it in its level; record it in the system page.
4. **Art and sound:** a placeholder until the real one is found or made.
5. **Run** a fight to a win and a loss; logs clean. Then `save-work`.
```

*(This is an example. Your game's systems will differ.)*

The pattern: interview, data, place, placeholder asset, run, save.

## A Godot editor MCP server

Run bootstrap with the server's name (or add later): it writes `.claude/rules/godot-mcp.md` and
`.claude/agents/playtester.md`, whose `tools:` line names the server. Pin the server's version in
`.mcp.json` so every machine runs the same one, and approve it per project with
`enabledMcpjsonServers` in `.claude/settings.json`.

## Your own hooks

If your project's settings already register a hook script with the same name as one of the kit's
(`guard-paths.sh`, `gd-format-lint.sh`, `stop-check.sh`, `session-start.sh`,
`prompt-reminder.sh`), the kit's copy stands down, so the same job never runs twice. To use the
kit's instead, remove yours. The sixth, `shell-stamp.sh`, only writes a time stamp before each
shell command (so the lint hook can see what the command changed) and can't be replaced yet.

## Turn something off

- **A rule:** delete or edit its file in `.claude/rules/`, and its line in CLAUDE.md "Hard rules"
  if it has one.
- **A hook:** there is no switch per hook yet. Replace one with your own script of the same name
  (above), or disable the whole plugin for the project in `/plugin`.
- **A skill:** it runs only when asked or matched; nothing to turn off.
- **The asset search** (`godot-sourcing` and its connection to the 3D Asset Server): it is a
  separate plugin; disable or uninstall it in `/plugin`, and the kit works without it.

## Remove the kit

1. Uninstall the plugin: `/plugin uninstall godot-accel@godot-accel` (and
   `godot-sourcing@godot-accel`, if you added it).
2. Turn off its git hooks: `git config --unset core.hooksPath`.
3. Delete the `>>> godot-accel >>>` blocks from `.gitignore` and `.gitattributes`.
4. In `.claude/settings.json`, remove what bootstrap merged in: compare it with the kit's
   [suggested settings](../plugins/godot-accel/skills/bootstrap/templates/dot-claude/settings.suggested.json)
   and delete their `permissions` entries, `"autoMemoryEnabled": false` and
   `"worktree": {"baseRef": "head"}`.
5. Want untyped GDScript back? Delete `gdscript/warnings/untyped_declaration=2` from
   `project.godot`.

The notes are plain files and stay useful without the kit: `CLAUDE.md`, `docs/`,
`.claude/rules/` and `.claude/memory/`. Delete `tools/dev.sh`, `tests/smoke_check.*`,
`.githooks/`, `gdlintrc` and `.claude/godot-accel/` if you don't want them.

## Testing changes

To try a modified copy of the kit:

```bash
claude --plugin-dir ./plugins/godot-accel
```

in a throwaway Godot project. After editing the plugin mid-session, run `/reload-plugins`.
