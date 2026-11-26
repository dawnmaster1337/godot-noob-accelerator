# Engine and tool quirks

The one home for engine, tool and shell quirks; read before debugging, not every session.
Budget: `.claude/budgets.md`.
A quirk that a script can own moves into the script (`tools/dev.sh`) and leaves this page.
User preferences go to `.claude/memory/`, not here.

One line per quirk: the symptom, then the fix. Tag each with where it was seen: *Godot 4.7,
verified 2026-11* (reproduced on that version) or *seen 2026-10* (reported, not reproduced). After
a Godot upgrade, re-check the quirks tagged with an older version, or retire them.

## Editor and MCP

- *Seen 2026-11:* a key or server added to a desktop AI app's MCP config is gone after the
  restart → the app writes its remembered config back when it starts, over edits made while it
  ran. Quit the app fully, edit the file, then launch. Keep a server's key in the config's `env`
  block, never inline in the command arguments, and check a key by its shape only (length,
  prefix), never by printing it.

## Headless checks

- *Godot 4.x:* a new `class_name` is "not found" in a headless run → `tools/dev.sh refresh`
  first (it rebuilds the class cache).
- *Seen 2026-10:* every frame-time measurement reads the monitor's refresh rate (about 60, 144,
  165 fps) → vsync caps it; measure with `--disable-vsync` (a driver can still force vsync).
- *Seen 2026-10:* frame times only mean something when nothing else uses the GPU (another editor,
  a headless bot, a recording) → compare against the previous commit under the same load.
- *Godot 4.7, verified 2026-11:* headless Godot keeps no MultiMesh instance data: the buffer
  reads back empty, transforms as zero and custom data as `(0, 0, 0, 1)` → check instance data in
  a run with a renderer, not in a headless test.
- *Seen 2026-11:* a texture imported only by headless runs stays lossless with no mipmaps, so far
  surfaces sparkle and cost frame time → set `compress/mode=2` and `mipmaps/generate=true` in its
  `.import` file, and add a check over the folder.

## GDScript and Godot

- *Godot 4.7, verified 2026-11:* JSON numbers load as floats: for `JSON.parse_string("[3]")`,
  `arr.has(3)` and `3 in arr` are false (`arr[0] == 3` is true), and int dictionary keys miss
  too → convert with `int()` before lookups.
- *Godot 4.7, verified 2026-11:* `load(path)` returns the cached instance the game already holds,
  so a "file vs game" comparison compares a thing with itself → load with
  `ResourceLoader.CACHE_MODE_IGNORE_DEEP`.
- *Godot 4.7, verified 2026-11:* a `.tres` stores only values that differ from the script's
  default: a preset that looks nearly empty is normal, and a changed default reaches every preset
  that doesn't store that value.
- *Godot 4.7, verified 2026-11:* `ResourceSaver.save()` from a running game or script drops
  `uid="uid://…"` from `[ext_resource]` lines and can drop the file's own uid → expect it in the
  diff; save from the editor when references matter.
- *Godot 4.7, verified 2026-11:* a method named like an Object virtual (`_set`, `_get`, `_init`,
  `_notification`) overrides it: a helper `_set()` runs for every property set, `name` included
  → name helpers without the leading underscore pattern (`set_value`).
- *Godot 4.7, verified 2026-11:* `Basis(axis, angle).scaled(s)` scales along the parent's axes
  after the turn, so a non-uniform scale on a turned object comes out sheared → use
  `Basis(axis, angle) * Basis.from_scale(s)` (scale in the object's own axes).
- *Godot 4.7, verified 2026-11:* after renaming the game, saves and settings seem lost →
  `user://` is named after `application/config/name`. Before the first release, set
  `config/use_custom_user_dir` and `config/custom_user_dir_name`; after it, move the old folder
  on first start (not while the old build still runs: it keeps writing there).
- *Seen 2026-11:* a hash or noise of an interpolated shader `varying` speckles across a face,
  even when every vertex holds the same value → declare it `varying flat`.
- *Godot 4.x:* with physics interpolation on, a node moved by code (respawn, teleport) smears
  across the screen for a frame → call `reset_physics_interpolation()` right after moving it.
- *Seen 2026-10:* shrinking the obvious control doesn't fix an overflowing layout → print
  `get_combined_minimum_size()` for each child of the container first: one child sets the size,
  and it is often not the one that looks biggest.

## Shell, git, agents

- *Seen 2026-10:* a background wait or kill with `pgrep -f`/`pkill -f '<pattern>'` hangs or kills
  its own shell (the pattern is in the shell's own command line) → wait on the PID
  (`while kill -0 $pid`), on an output file, or write the pattern so it can't match itself
  (`pgrep -f '[b]uild.py'`).
- *Seen 2026-11:* a command fails in one place and works in another → the agent's Bash tool, the
  user's terminal and the desktop app's Terminal panel can run different shells (bash, zsh,
  fish). In zsh an unmatched `*.md` is an error ("no matches found"), a word starting with `=` is
  a command lookup (`echo ===` fails with "not found"), and a `$VAR` holding several words stays
  one argument → write agent commands in POSIX sh and quote such words; a longer command for the
  user goes in a script file run with `sh`.
- *Seen 2026-10:* `git clone` or `git push` says "Repository not found" with several `gh`
  accounts logged in → the active account has no access. One clone or push as the owner, without
  switching accounts (for a clone, `clone <url>` in place of `push`):
  `git -c credential.helper= -c "credential.helper=!f() { echo username=<account>; echo password=\$(gh auth token -u <account>); }; f" push`
- *Seen 2026-10 (Linux):* window captures come out pure black → the desktop is locked; check
  first (`loginctl show-session <id> -p LockedHint`) and say so instead of sending black images.
  It locks again when idle: once the user unlocks it, take every capture and frame-time measure
  the task needs first.
- *Seen 2026-11:* a session opened in a parent folder of the project loads none of its agents,
  skills or hooks → open the session in the project's own folder.
- *Seen 2026-11:* parallel subagents share the session's scratch folder, and one truncated
  another's build log → give each agent its own log names in its brief.
- *Seen 2026-11:* a build longer than a tool call's 10-minute limit is cut off → run it in the
  background and wait on its output; finish every edit first (a late tweak costs another build).
- *Seen 2026-11 (Claude desktop):* with the user on Remote Control (a phone), starting a new
  session is refused → do the work from this session; parallel pieces go to subagents. Another
  repository: read its CLAUDE.md, rules and STATUS first, and keep its docs in it.
- *Seen 2026-11 (macOS desktop app):* Read or Bash can't open a file the user attached from
  outside the project (permission denied) → ask for access to that folder (the desktop app can
  ask; the user approves), or ask the user to drop the file into `inbox/`.
- *Claude Code:* a new agent worktree starts from origin's default branch, without unpushed
  commits, unless `worktree.baseRef` is `"head"` (the kit's settings set it) → any other tool:
  `git merge --ff-only <local tip>` in the worktree before work starts, or push first.
- *Seen 2026-11:* a new git worktree in a project using Git LFS opens in Godot with broken art
  or sounds → it holds LFS pointer files: `git lfs pull` in the worktree before opening Godot.
