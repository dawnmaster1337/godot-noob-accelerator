# Contributing

Thanks for helping. The kit improves from what real projects run into.

## Ways to help

1. **Feedback** (no code): open an issue with the **Feedback** template.
2. **Learnings** from your project: run `/godot-accel:harvest-learnings` in it and paste each
   body into an issue with the **Learning** template.
3. **Pull requests**: fixes to skills, templates, hooks or docs.

## Rules for changes

- **Process, not content.** The kit holds how a project is run. No game content, story, assets or
  personal details; an example is tiny, invented and marked *example*.
- **Not engine knowledge.** How to build a Godot system belongs in
  [GodotPrompter](https://github.com/jame581/GodotPrompter); link to it instead.
- **Every rule needs a why:** say what went wrong without it.
- **A rule earns its place.** It went wrong in more than one project, Claude doesn't already do
  it unprompted, and nothing cheaper can hold it. Cheapest first: a check, setting or hook; a
  step in a skill; a path-scoped rule; and only last a line that loads every session. What a new
  project loads every session (CLAUDE.md plus rules without `paths:`) stays under 9,000
  characters (`tests/run.sh` checks): a new always-loaded line retires or merges another.
- **Budgets:** each skill and agent under 4,000 characters (`bootstrap` and `realign`, run once
  per project, excepted); the generated `CLAUDE.md` under 200 lines. A skill's body loads only
  when it runs, so the number is a nudge toward steps and pointers, not a target. Prefer a
  pointer to a rule's one home over a copy.
- **A skill's `!` commands can't fail:** a failing one aborts the whole skill before Claude sees
  it (a `git log` in a repo with no commits did). Each ends in `; true` or `|| echo "…"`;
  `tests/run.sh` checks every one.
- **A rule that must hold is a check, a setting or a hook,** not only a sentence: deny and ask
  rules in `settings.suggested.json`, a `tools/dev.sh` verb, a hook. Prose rules are for judgement.
- **Hooks must be portable:** no absolute paths; check every tool they call and exit 0 cleanly if
  it's missing; do nothing outside a Godot project.
- **Bootstrap never overwrites** a user's file.
- Skill descriptions trigger on how people actually talk ("save work", "I want to add…"), put
  those phrases first and stay under 250 characters (`tests/run.sh` checks). Claude Code gives
  the list of all installed skills about 1% of its context and drops descriptions, least-used
  first, when it overflows; the phrase table in the CLAUDE.md template is the backstop, so a new
  skill gets a row there too.

## Before opening a PR

```bash
tests/run.sh
```

It builds throwaway projects from the templates and runs every `tools/dev.sh` verb, the plugin's
hooks and the git hooks against them, failure cases included, plus `claude plugin validate`,
`bash -n` and shellcheck. It needs `godot` and gdtoolkit on PATH. CI
(`.github/workflows/tests.yml`) runs it on every push, with real GUT and gdUnit4 as well.

To run the kit's own git checks on your clone of this repo:
`git config core.hooksPath plugins/godot-accel/skills/bootstrap/templates/dot-githooks`.

Then try it end to end (the smoke test in [docs/customising.md](docs/customising.md#testing-changes)).
Evals live in `plugins/godot-accel/evals/`; they make real model calls, so run them only when
you mean to (`claude plugin eval plugins/godot-accel --scaffold --allow-tools Bash Write Edit --runs 1`;
cases with a `fixture.sh` need `--scaffold`, or they run in an empty folder).

Add a line to [CHANGELOG.md](CHANGELOG.md) under "Unreleased".

**A version names one set of plugin files.** The first change to a plugin after a release bumps
its `version` (`plugins/<plugin>/.claude-plugin/plugin.json`) in the same commit, to the next
number with a pre-release suffix (`0.6.2-beta.1`); the release drops the suffix. Users only get
an update when that version changes, and a project's kit-version stamp can't tell two builds of
one number apart. `tests/run.sh` fails when a plugin differs from the last release tag under the
same version.

## Graphics

Every picture is drawn by `python3 assets/src/make_art.py`: change the words or the layout there
and run it, never edit an SVG by hand. The README's graphics (`assets/src/readme_art.py`) each come
in a light and a dark version, switched in the page with `<picture>`. Three rules: a graphic
illustrates and the page carries every fact as text too; nothing a reader needs is under about
11 px on a 360 px phone, so canvases are narrow and type is large; one drawing serves both
themes, and only the `Theme` changes.

## godot-sourcing

The second plugin holds **where to look and which licences are safe**, never assets. It never
leans towards finding or building: it asks the user which, first. It is optional
(installed on its own, `/plugin install godot-sourcing@godot-accel`): it connects to a
third-party server each session, so the user chooses it. The same
rules apply (budgets, a why for every rule). Its `skills/find-assets/sources.md` describes other
people's sites and APIs, which change: when one answers differently, fix the line and its date.
Its evals need the web: `claude plugin eval plugins/godot-sourcing --scaffold --allow-tools Bash
WebSearch WebFetch --allow-real-servers --runs 1` (without `--allow-real-servers` the
3D Asset Server isn't started and the skill falls back to web search).
