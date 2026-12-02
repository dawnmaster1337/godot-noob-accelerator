# Kit 0.7.0: the lean update

0.7.0 cuts what a project loads every session to about a third: three rule files become kit
skills that load only when needed, `git.md` folds into CLAUDE.md, `save-work` and settings, and
`ship-check` becomes save-work's gate. Safe by construction: one commit the user can revert,
nothing the project wrote is dropped without a yes, and the checks pass before and after.

## Before

1. Clean tree (`save-work` first). Note `git rev-parse --short HEAD`: the way back.
2. Baseline: `tools/dev.sh check` and `budget`; quote their last lines. A check already failing
   is not the update's: note it.
3. Measure what loads every session: `CLAUDE.md`, `.claude/memory/MEMORY.md` and every
   `.claude/rules/*.md` without `paths:` frontmatter (`wc -m`). Say the total.

## Sort every bullet

In CLAUDE.md's "Hard rules" and "Workflow", and in the project's `working-with-user.md`,
`git.md`, `handing-over.md`, `showing-work.md`, `parallel-work.md` and `paid-tools.md`, sort
each `- ` bullet (CLAUDE.md's other sections keep the project's text as it is):

- **kit:** it begins like a line under its file's heading in `kit-lines.md` (the first 58
  characters, placeholders filled). The new template, a kit skill (`show-work`,
  `parallel-work`, `paid-tools`, `save-work`) or a setting now does its job.
- **kit, reworded:** the same rule as a kit line with only words changed ("owner" for "user",
  a renamed file) and nothing added. Listed in one table for one yes; on a no, it is project.
- **project:** anything else: the project's own lessons, names, tools and numbers. When unsure,
  it is project.

## Show and ask

One short table per file: bullets retired (kit, and where each job went) and bullets kept
(project). Then the project bullets, up to five at a time, each with a recommended home:

- how the user wants to work → `.claude/rules/working-with-user.md` (still loads every session);
- showing results, agents, long jobs, paid calls → `.claude/godot-accel/show-work.md`,
  `parallel-work.md` or `paid-tools.md` (that kit skill reads it when it runs);
- files of one kind → the matching path-scoped rule (`gdscript.md`, `scenes.md`, `tuning.md`,
  `checks.md`, `docs.md`);
- git → CLAUDE.md "Hard rules" if binding, else a memory file;
- said by another home already, or no longer true → cut, recommended only when you can name
  that home or the reason.

Never reword a bullet while moving it.

## Apply

1. `working-with-user.md`: the kit's new template, plus the project bullets placed there.
2. Move the other project bullets; then `git rm` the emptied `git.md`, `handing-over.md`,
   `showing-work.md`, `parallel-work.md` and `paid-tools.md`.
3. CLAUDE.md: the new template's sections, keeping the project's own text (name, pitch,
   pillars, rows it added to "How this project is run", its own Hard rules and Workflow lines,
   any section the template lacks). Kit lines are replaced by the template's. Show the diff first.
4. `.claude/settings.json`: offer the new `git add -A` / `git commit -a` deny rules; auto mode
   can't write the file, so give the command.
5. `.claude/rules/sourcing.md` → `git mv` to `.claude/sourcing.md` (it loaded every session).
6. `shape.md`: the kit's new table (no Entries column, fewer required headings, the
   `.claude/sourcing.md` row); "This project's own rows" stay as they are.
7. A project skill forking a kit skill (`ship-check`, `save-work`, `trim-context`): name it.
   `ship-check` is save-work's gate now; the project's own steps go in
   `.claude/godot-accel/save-work.md`. Ask before deleting any project skill.
8. `.claude/budgets.md`: offer `CLAUDE.md` 6,000 if the new CLAUDE.md fits.

## After

1. The Before checks again, plus `tools/dev.sh audit`; quote them. A check that passed before
   and fails now → fix or undo the step that broke it.
2. Measure again: report before → after characters.
3. One commit on yes ("Update to godot-accel 0.7.0: lean always-loaded rules"), and give the
   user the way back: `git revert <that commit>`.
