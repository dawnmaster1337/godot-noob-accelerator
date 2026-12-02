---
name: show-work
description: Before showing the user a look, render, screenshot, generated art, sound, UI change or measurement in a Godot project. Checks first, look yourself, show neutrally beside the approved example, sort defects from taste.
---

!`cat .claude/godot-accel/show-work.md 2>/dev/null; true`

Project steps (from `.claude/godot-accel/show-work.md`, shown above if any) apply too. Why this
exists: the user must never be the QA for defects a check or a look would have caught, and
must never be told how to feel about their own game.

1. **Checks first:** run the checks for what you touched (its system page in `docs/systems/`
   names them) and quote their output. A check that already failed before your change: say so
   and log it in `docs/known-bugs.md`; never skip or hide it.
2. **Use what's held:** before making a look, an asset or a placeholder, list what the project
   already holds that could drive it (assets, data fields, `docs/research/`, an adopted addon's
   own settings) and say which you use. A value with no source is marked as a guess.
3. **Look yourself first:** every frame, view or case, not only the one the user named. Measure
   the cause before fixing a complaint, and say it. A feature placed many times: measure its
   spread (distinct values), not one render. A size you quote is measured on the render, not
   taken from layout numbers. A number that moves when you change how you sample it is a fault
   in the check: measure it a second way.
4. **A UI change is done only when seen:** with an editor MCP, drive it, do the thing and take a
   screenshot. Without one, hand it over as not yet seen and add it to STATUS's "Not yet seen
   working". A synthetic key or click may never reach the code: confirm it did before writing
   "doesn't work".
5. **Sort every finding,** yours and a reviewer's. One you can state as a measurement against
   our own approved work (a missing part, two sides that differ, a broken edge) is a **defect**:
   fix it, then show. One about preference is **taste**: show it with the number; the user
   decides.
6. **Show neutrally:** a still beside the approved example it should match, with the numbers.
   Never call it good or done-looking, and never call it unusable. Several options go on one
   labelled sheet, with a recommendation. A fault the user can't name ("it looks off"): show
   the candidate causes side by side; the user points.
7. **No redo before the verdict:** a result that can only be fixed by making it again (above all
   a paid one) is shown as it is. Don't propose or price a redo until the user has judged it.
8. **Cheapest view first:** stills by default; a clip only when asked or when a still can't show
   the motion bug (say how long it takes). Clips are sent, never committed. A capture script you
   will run again goes in `tools/`. A regenerated file that didn't really change is reverted.
