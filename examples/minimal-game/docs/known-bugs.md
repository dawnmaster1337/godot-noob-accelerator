# Known bugs

The one list of bugs known and not yet fixed. Check it before fixing a bug; update it in the same
change as the fix. Budget: `.claude/budgets.md`.

## Open

### The frog can land where a pad has sunk
- Status: open
- Area: hopping
- Reported: 2026-03-14 (user, playtest)
- Repro: land on a pad, hop on before it sinks, then hop back towards it during the 2 s it is
  gone.
- Expected: the frog hops to the nearest pad that is above water.
- Actual: the frog lands on the empty water where the pad was, and nothing happens. The hop
  target (`scripts/frog.gd`) doesn't skip sunk pads.

## Fixed

- 2026-03-13 Hop target picked a pad behind the frog: angle compared in degrees and radians →
  both in radians.
