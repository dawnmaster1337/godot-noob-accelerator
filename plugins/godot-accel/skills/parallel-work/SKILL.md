---
name: parallel-work
description: Before starting subagents, worktree sessions, parallel builds or long background jobs in a Godot project. Splits the files between agents, keeps shared docs with the main session, checks what comes back.
---

!`cat .claude/godot-accel/parallel-work.md 2>/dev/null; true`

Project steps (from `.claude/godot-accel/parallel-work.md`, shown above if any) apply too. Why
this exists: parallel agents that share files, docs or the build overwrite each other, run out
of memory, or report work that isn't there.

1. **Worth it?** Parallel agents cost tokens. Use them for independent pieces, big searches
   whose output would flood this session, or a review that must not see your reasoning.
2. **Each writer in its own worktree.** Link git-ignored inputs (raw data, caches) from the main
   checkout and `git lfs pull` there. Repo-wide scripts and formatters skip `.claude/worktrees/`.
3. **Each brief divides the files:** the files the agent owns, the files it must not touch, and
   its own log names. Integration files (the main scene, project settings) stay with the main
   session. Commit shared definitions (a field, an interface) before starting the agents.
4. **Agents commit code only,** never generated outputs, and never edit shared docs
   (`docs/STATUS.md`, plans, logs): they return that text in their report.
5. **One heavy job at a time:** builds and exports share one lock
   (`flock /tmp/<project>-build.lock <command>`); only one agent runs the game or captures the
   screen.
6. **Delegated work is a claim:** check a subagent's numbers, links and diff before building on
   them or repeating them to the user.
7. **After merging an agent's branch:** the main session rebuilds once and runs the checks.
   `git status` in its worktree (keep any uncommitted file that isn't a generated output), then
   `git worktree remove <path>` and `git worktree prune`. Keep worktrees whose branch isn't
   merged.
8. **Long work, regular news:** give an estimate before work longer than a few minutes and one
   line at each milestone. "eta?" gets what is done, what is left and a time range.
9. **One runner per command:** say "run this" (then wait) or "I'll run it", never both. Once the
   user has started a step, keep off it; when they report back, check what is on disk.
