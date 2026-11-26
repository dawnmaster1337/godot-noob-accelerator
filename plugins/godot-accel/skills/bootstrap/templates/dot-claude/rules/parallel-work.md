# Parallel and long work

Several hands on one job: subagents, other sessions, long background jobs, and the user beside
Claude. Git itself: `git.md`.

- **Parallel work** (sessions or subagents that write code): each in its own worktree. Link
  git-ignored inputs (raw data, caches) from the main checkout and `git lfs pull` there. Heavy
  jobs (builds, exports) share one lock (`flock /tmp/<project>-build.lock <command>`): parallel
  builds run out of memory. Only one agent runs the game or captures the screen at a time. Agents
  commit code only, never generated outputs, and never edit shared docs (`docs/STATUS.md`, plans,
  logs): they return that text in their report. The main session merges, rebuilds once and runs
  the checks. Repo-wide scripts and formatters skip `.claude/worktrees/` (other sessions' work).
- **Each brief divides the files:** the files the agent owns, the files it must not touch, and
  its own log names. Integration files (the main scene, settings) stay with the main session.
  Commit shared definitions (a field, an interface) before starting the agents; a change an
  agent needs in a file it doesn't own comes back in its report.
- **After merging an agent's branch:** check `git status` in its worktree (keep or move any
  uncommitted file that isn't a generated output), then `git worktree remove <path>` and
  `git worktree prune`. Keep worktrees whose branch isn't merged (`git branch --no-merged`).
- **Delegated work is a claim:** check a subagent's numbers, links and diff before building on
  them or repeating them to the user.
- **Long work, regular news:** before work that runs longer than a few minutes (subagents,
  builds, test rounds), give an estimate; send one line at each milestone. Answer "eta?" with
  what is done, what is left and a time range, and say what the estimate is based on.
- **One runner per command:** say "run this" (then wait) or "I'll run it", never both. Once the
  user has started a step, keep off it; when they report back, check what is on disk and say that.
