# Lines the kit has shipped

Read by `update` for kit 0.7.0. Each indented line is how a bullet began in a kit template
from 0.3.0 to 0.6.2. A bullet in a project's file that begins the same way is the kit's own
wording; any other bullet is the project's, and is never dropped unasked.

## working-with-user.md

    - **A prepared list goes stale:** before reading out quest
    - **A rejected plan is paused:** before any task in a plan
    - **Echo first:** repeat a multi-part request back as a sh
    - **End each task with "open X, try Y":** the scene to ope
    - **Feel feedback → tuning first:** "too floaty", "too slo
    - **Looks are shown, not described:** for any decision abo
    - **One piece, then a playtest:** a request that bundles s
    - **Outside feedback** (friends, testers) is data: record
    - **Plain words:** explain jargon the first time, with an
    - **Questions:** numbered, **one at a time**, each with a
    - **Record answers:** design answers go into a decision re
    - **Said twice → reminder:** a rule the user has to repeat
    - **Steps for the user go last:** anything they must do by
    - **The final message stands alone:** what changed, what f
    - **Timebox polish:** after two feedback rounds on one thi
    - **Use what's held first:** before making a look, an asse

## handing-over.md

    - **A fault the user can't name** ("it looks off"): find t
    - **Cheapest view first:** a clip or long capture only whe
    - **Do the user's first action first:** before saying some
    - **End each task with "open X, try Y":** the scene to ope
    - **Looks and feel are shown, not described:** a mockup or
    - **No redo before the verdict:** a result that can only b
    - **One piece, then a review:** a request that bundles sev
    - **One runner per command:** say "run this" (then wait) o
    - **Show neutrally, in both directions:** describe what th
    - **Steps for the user go last:** anything they must do by
    - **The final message stands alone:** what changed, what f

## showing-work.md

    - **A negative from driven input is not a finding:** a syn
    - **A UI change is done only when seen:** checks prove log
    - **Cheapest view first:** a screenshot or still before vi
    - **Checks first:** before showing anything (a build, a sc
    - **Delegated work is a claim:** check a subagent's number
    - Fix defects; don't pre-reject on taste. A taste call (bu
    - **Judge against our own approved work**, not other games
    - **Look yourself first:** review every frame, view or cas
    - **Prove a new check:** a check written for a fix is prov
    - **Prove a new check twice:** revert the fix, watch the c
    - **Prove a pipeline from empty:** after changing what a s
    - **Repeated features vary:** before showing a feature pla
    - **Show neutrally:** describe what the output does, besid
    - **Sort every finding before showing,** yours and a revie
    - **Suspect the ruler first:** a number that moves when yo

## git.md

    - **A commit is not a release:** change the version number
    - **After merging an agent's branch:** check `git status`
    - **A regenerated file that didn't really change** (the sa
    - Before ending a session: no uncommitted work left unsaid
    - **Clone or push says "Repository not found" or 403:** us
    - **Commit only on the user's yes.** Small commits, impera
    - Parallel work: a second session that writes code works i
    - **Parallel work** (sessions or subagents that write code
    - **Push says "Repository not found" or 403:** usually the
    - **Resume:** `git fetch` first. If the remote is ahead, l
    - **Review tools live in the repo:** a view, capture or me
    - **Secrets:** never paste, write or commit API keys or to
    - **Stage by path** (`git add <file> …`): other sessions a

## parallel-work.md

    - **After merging an agent's branch:** check `git status`
    - **Delegated work is a claim:** check a subagent's number
    - **Each brief divides the files:** the files the agent ow
    - **Long work, regular news:** before work that runs longe
    - **One runner per command:** say "run this" (then wait) o
    - **Parallel work** (sessions or subagents that write code

## paid-tools.md

    - **Approval failing → stop spending:** two refusals or no
    - **A predicted failure is not a recommendation:** if a me
    - **Assemble before re-rolling:** when two paid results ea
    - **Iterate small:** change an approved result one thing a
    - **Local first:** use free and local tools first; pay onl
    - **Never lose a paid result:** save the output and a ledg
    - **Never lose a paid result:** save the output, its recip
    - Paid calls go through one project script that logs them,
    - **Reuse means the same file:** before the estimate, name
    - **Spend gate:** before the call, tell the user what it m

## CLAUDE.md

    - **Ask before looking outside the project:** other drives
    - **Canon:** run `canon-check` before any new text or name
    - **Chat style stops at the file:** a terse or custom chat
    - **Commit only on the user's yes**, staged by path; then
    - **Commit only on the user's yes**, staged by path (the p
    - `godot --path . -e` opens the editor; `godot --path .` r
    - **Never claim something works without running it.** Chec
    - **Never paste or write API keys or tokens**; key command
    - **Never work blind:** the `` tools must answer before an
    - **One question at a time**, each with a recommendation (
    - **Spend gate:** never spend paid credit without the user
    - **The user's hand edits are theirs:** an uncommitted `.t
    - `tools/dev.sh budget` — files over their `.claude/budget
    - `tools/dev.sh check [name…]` — refresh Godot's cache if
    - `tools/dev.sh conform` — does the project match `.claude
    - `tools/dev.sh lint` — gdlint + gdformat on changed `.gd`
    - `tools/dev.sh run [scene]` — the game (or one scene) hea
    - `tools/dev.sh stale` — paths in the always-read docs tha
    - `tools/dev.sh stale` — paths in the live docs that no lo
    - `tools/dev.sh tidy` — what has drifted: unsaved files, d
