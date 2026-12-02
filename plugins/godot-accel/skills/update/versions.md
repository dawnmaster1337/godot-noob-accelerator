**Version notes.** Step 3 applies each note newer than the project's version, oldest first.

- **Kit 0.5.0:** `tests/smoke_check.*` replaces the `2 + 2` example (delete `example_check.*` if
  unchanged); new ask and deny rules for `.claude/settings.json`; an `autoMemoryDirectory`
  pointing at `.claude/memory` loads memory twice: the user removes it.
- **Kit 0.6.0:** the hand-over lines of `working-with-user.md` (looks, review, "open X, try Y",
  steps last, final message) moved to `handing-over.md`: move the project's wording with them.
  `tools/dev.sh` from 0.5.0 on clears the stop check's list (older: the check is off).
- **Kit 0.7.0** (includes the unreleased 0.6.2 betas): first follow
  `${CLAUDE_SKILL_DIR}/lean-0.7.0.md`, which retires five rule files and rebuilds CLAUDE.md.
  Then, as the other notes:
  - `"autoMemoryEnabled": false` for `.claude/settings.json` (one memory: the repo's); offer to
    move what Claude's own memory holds into `.claude/memory/` first.
  - New: `gdlintrc` (GDScript projects; a project's own `gdlintrc` or `.gdlintrc` keeps it,
    offer `unused-argument` for its `disable` list), `tools/dev.sh audit`, a smoke check that
    loads every resource and shader, a throwaway `user://` for checks, `pre-commit` that formats
    a file staged whole. `conform` no longer checks task, bug or decision line formats.
  - `docs/STATUS.md` gets a "Not yet seen working" section (the shape's STATUS row asks for it).
  - `.claude/budgets.md`: memory index 3,000, reminder 700, quirks 10,000, CLAUDE.md 6,000 (offer
    only if it fits). A project's own numbers stay.
