---
paths:
  - "tests/**"
  - "**/tests/**"
  - "tools/**"
---

# Checks and tool scripts

How a check is written and trusted, and what the project's scripts may assume. Running the
checks before showing anything: the `show-work` skill.

- **Prove a new check twice:** revert the fix, watch the check fail, restore it; quote both lines.
  A break must cross the threshold it tests: work out the margin, then exceed it. Then prove its
  inputs were real: assert the contact, the press, the collision happened, not only the outcome.
  "Nothing happened" can't tell a working guard from a test that never got there, and comparing
  two references to one object always passes. A check that never failed is untested.
- **Prove a pipeline from empty:** after changing what a step reads or when it runs, do a clean
  full run, not that step over old outputs (they hide missing inputs and wrong order).
- **A failure names itself:** a check runner prints `FAIL <name>: <detail>` for every failure and
  a pass count at the end; an exit code alone is not a result. Fix a runner that fails silently
  before trusting it again.
- **Checks never touch the user's real data:** tests and checks point `user://`, settings and
  caches at a throwaway folder (`tools/dev.sh` does this for its Godot runs on Linux). A change
  that adds a new way to read or write that data extends the fakes in the same commit; a guard
  fails the run if the real files change.
- **Scripts name what they need:** a script calls only the tools
  `docs/guides/setup-new-machine.md` lists. Anything else is checked first, with the package to
  install (`command -v zip >/dev/null || { echo "zip missing: install zip"; exit 1; }`), and
  added to that list.
