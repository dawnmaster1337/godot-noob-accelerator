# Project status — resume here

Updated 2026-03-14 (session 4). Read this first. Keep it under its budget (`.claude/budgets.md`):
finished items are deleted (git keeps the history), queues live in the plan, bugs in
`docs/known-bugs.md`. No session logs: `git log` is the history.

## Resume here

**Done:** the frog hops pad to pad (session 2); pads sink 0.6 s after a landing and come back
2 s later (session 3). Tuning in `resources/hop_tuning.tres`. 3 checks pass.

**Next (the user's order):** (1) the sink warning wobble, task 3 of
`docs/plans/2026-03-12-sinking-pads.md`; (2) the run ending on a sunk pad, task 4; (3) the open
bug in `docs/known-bugs.md`; then score (roadmap 0.3).

## Not yet seen working

- A pad sinking, on a real screen: the checks prove the 0.6 s timing, not how it looks. Settled
  by a screenshot of a pad 0.3 s into its sink.

## Open questions for the user (the only list; none blocking)

1. Task 4 ends the run, and the restart screen is roadmap 1.1. Until then, should a lost run
   restart at once, or freeze until you press hop? Recommendation: freeze until you press hop,
   so the one button does everything (pillar 1).
