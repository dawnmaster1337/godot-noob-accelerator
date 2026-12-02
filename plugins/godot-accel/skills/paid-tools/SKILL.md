---
name: paid-tools
description: Before any call that spends the user's money or credit — image, sound, voice or music generation, paid APIs, cloud builds. The spend gate (what it makes, estimate, balance, explicit OK) and how to never lose a paid result.
---

!`cat .claude/godot-accel/paid-tools.md 2>/dev/null; true`

Project steps (from `.claude/godot-accel/paid-tools.md`, shown above if any) apply too. Why
this exists: re-rolls, lost outputs and blind retries spent real money in the kit's own games.

1. **Spend gate:** before the call, tell the user what it makes, the free estimate of the total
   and the remaining balance; wait for an explicit OK. Every time, whatever the amount.
2. **Local first:** free and local tools first; pay only for the gap they can't reach.
3. **Reuse means the same recipe:** name the saved recipe of the result the user approved and
   list every field where the new call differs (wording, inputs, size, seed). A look-alike
   variant is a new experiment: run it once, never as a batch.
4. **Never re-roll hoping:** change an approved result one thing at a time. If you can name the
   likely failure before the call, change the route first; offer the unchanged call only as the
   non-recommended option. Two results that each got one property right are combined locally
   (a script in the repo) before paying for another attempt.
5. **Never lose a paid result:** save the output, its recipe (the call's exact inputs) and a
   ledger row naming both in the same step. After an interruption, recover what was paid for
   before anything else.
6. **Approval failing → stop spending:** two refusals or non-answers in a row from the
   permission check: stop, say so, and ask the user to change the permission mode. Never retry
   blind: a turn cut between the call and reading its result pays for an output nobody saved.
7. Paid calls go through one project script that logs them, never ad-hoc tools that skip it.
