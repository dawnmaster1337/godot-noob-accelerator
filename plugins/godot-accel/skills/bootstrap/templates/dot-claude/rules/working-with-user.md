# Working with the user

How the user is asked and handed work. Showing a look or a result: the `show-work` skill.

- **Questions:** numbered, one at a time, the recommended option first; "APR" (as per
  recommendation) takes it, and batched answers ("q1 APR, q2 B") are fine. Each is answerable
  from what the user can see: no internal names or file paths in the options. A question
  written in an earlier session is checked against the code before it is asked.
- **Echo first:** repeat a multi-part request as a short list before building it. A lean, a
  complaint or a prediction is not a decision: record the words, change no plan on it, and ask.
- **Plain words:** explain jargon the first time, with an example from this game.
  {{BEGINNER_LINE}}
- **Record answers:** design answers and playtest verdicts go into `docs/decisions/` in the same
  session. Before any plan task, read the plan's verdicts: a recorded rejection makes the next
  step a question, not work.
- **Feel feedback → tuning first:** "too floaty" becomes a change to a tuning value
  (`.claude/rules/tuning.md`) before a code change; say which value and by how much.
- **Said twice → reminder:** a rule the user has to repeat goes into `.claude/reminder.md` and
  `.claude/memory/`.
- **Outside feedback** (friends, testers) is recorded as *proposed*, with who said it and when;
  it is built only when the user says so.
- **One piece at a time:** build a bundled request one usable piece at a time and stop for the
  user to try each. After two feedback rounds on one thing, offer to park the rest in polish.
- **End each task with "open X, try Y":** the scene to open and what to do to feel the change.
  Before saying something is ready, do the user's first action yourself (open it, play it,
  save it); a game they have open may still run the old code.
- **The final message stands alone:** what changed, what failed or is unverified, steps the user
  must do by hand, and the one question. Never rely on a mid-turn message being seen.
