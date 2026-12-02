#!/usr/bin/env bash
# The kit's own tests: build throwaway projects from the templates (the same builder the evals
# use) and run every tools/dev.sh verb, the plugin's hooks and the git hooks against them, the
# failure cases included. Needs bash, git, godot and gdtoolkit on PATH; CI (.github/workflows/)
# installs them. GUT_DIR / GDUNIT_DIR: folders holding addons/gut and addons/gdUnit4, to test the
# real addons too (CI downloads them). Run from anywhere: tests/run.sh
set -u
REPO=$(cd "$(dirname "$0")/.." && pwd)
PLUGIN=$REPO/plugins/godot-accel
export KIT_TEMPLATES=$PLUGIN/skills/bootstrap/templates
HOOKS=$PLUGIN/hooks
export PATH="$HOME/.local/bin:$PATH"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/kit-tests.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
pass=0
fail=0

ok() {
	pass=$((pass + 1))
	echo "  ok   $1"
}
bad() {
	fail=$((fail + 1))
	echo "  FAIL $1"
	[ -n "${2:-}" ] && printf '%s\n' "$2" | head -40 | sed 's/^/       /'
}
# expect <exit code> <label> <cmd...>: run cmd, compare its exit code.
expect() {
	local want=$1 label=$2 out code
	shift 2
	out=$("$@" 2>&1)
	code=$?
	if [ "$code" = "$want" ]; then ok "$label"; else bad "$label (exit $code, wanted $want)" "$out"; fi
}
# expect_out <regex> <label> <cmd...>: cmd's output (any exit code) matches regex.
expect_out() {
	local want=$1 label=$2 out
	shift 2
	out=$("$@" 2>&1)
	if printf '%s' "$out" | grep -qE -- "$want"; then ok "$label"; else bad "$label (no /$want/)" "$out"; fi
}
# project <dir> [game]: a bootstrapped project from the templates, committed.
project() {
	mkdir -p "$1"
	(cd "$1" && KIT_GAME=${2:-.} . "$PLUGIN/evals/lib/kit-project.sh" && git config core.hooksPath .githooks) >/dev/null
}
# hook <script> <json> [env...]: run a plugin hook in the current project with that input.
hook() {
	local script=$1 json=$2
	printf '%s' "$json" | CLAUDE_PROJECT_DIR=$PWD bash "$HOOKS/$script"
}
g() { git -c user.name=t -c user.email=t@example.invalid "$@"; }
# Godot 4.7's own new-script template (Node: Default), as the editor writes it.
GODOT_TEMPLATE_GD=$'extends Node\n\n\n# Called when the node enters the scene tree for the first time.\nfunc _ready() -> void:\n\tpass # Replace with function body.\n\n\n# Called every frame. \'delta\' is the elapsed time since the previous frame.\nfunc _process(delta: float) -> void:\n\tpass\n'

echo "== static"
for f in "$HOOKS"/*.sh "$KIT_TEMPLATES"/tools/dev.sh "$KIT_TEMPLATES"/dot-githooks/{pre-commit,commit-msg,pre-push,lib.sh} "$0"; do
	expect 0 "bash -n ${f#"$REPO"/}" bash -n "$f"
done
if command -v shellcheck >/dev/null 2>&1; then
	expect 0 "shellcheck hooks and dev.sh" shellcheck -S warning -x "$HOOKS"/*.sh "$KIT_TEMPLATES"/tools/dev.sh
fi
SOURCING=$REPO/plugins/godot-sourcing
for f in "$HOOKS/hooks.json" "$KIT_TEMPLATES/dot-claude/settings.suggested.json" "$PLUGIN/.claude-plugin/plugin.json" "$REPO/.claude-plugin/marketplace.json" "$SOURCING/.claude-plugin/plugin.json" "$SOURCING/.mcp.json"; do
	expect 0 "valid JSON ${f#"$REPO"/}" python3 -I -c 'import json,sys; json.load(open(sys.argv[1]))' "$f"
done
if command -v claude >/dev/null 2>&1; then
	expect 0 "claude plugin validate --strict" claude plugin validate "$PLUGIN" --strict
	expect 0 "claude plugin validate --strict (godot-sourcing)" claude plugin validate "$SOURCING" --strict
	expect 0 "claude plugin validate (marketplace)" claude plugin validate "$REPO"
fi
expect 0 "suggested settings turn off Claude Code's own memory (the project's is in the repo)" grep -q '"autoMemoryEnabled": false' "$KIT_TEMPLATES/dot-claude/settings.suggested.json"
# A released version label names one set of plugin files. Once a version is tagged, a change to
# that plugin needs a new version in the same commit: an install only updates when the version
# changes, and a project's kit-version stamp can't tell two builds of one number apart.
tag=$(git -C "$REPO" describe --tags --abbrev=0 2>/dev/null)
if [ -n "$tag" ]; then
	reused=$(for p in "$PLUGIN" "$SOURCING"; do
		rel=${p#"$REPO"/}
		was=$(git -C "$REPO" show "$tag:$rel/.claude-plugin/plugin.json" 2>/dev/null | sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' | head -1)
		now=$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$p/.claude-plugin/plugin.json" | head -1)
		[ "$was" = "$now" ] && ! git -C "$REPO" diff --quiet "$tag" -- "$rel" && echo "$rel is still $now but differs from $tag"
	done)
	[ -z "$reused" ] && ok "no plugin changed under a released version label ($tag)" || bad "plugin files changed without a version bump" "$reused"
else
	ok "no release tag in this clone: version labels not compared"
fi
# CONTRIBUTING's budget: each skill and agent under 4,000 characters (bootstrap and realign,
# run once per project, excepted).
over=$(for f in "$REPO"/plugins/*/skills/*/SKILL.md "$REPO"/plugins/*/agents/*.md; do
	[ -f "$f" ] || continue
	case "$f" in */skills/bootstrap/* | */skills/realign/*) continue ;; esac
	n=$(wc -c <"$f")
	[ "$n" -lt 4000 ] || echo "${f#"$REPO"/}: $n characters"
done)
[ -z "$over" ] && ok "every skill and agent under 4,000 characters" || bad "skills or agents over budget" "$over"
# Claude Code drops skill descriptions from its listing when many plugins are installed: short
# ones, trigger phrases first, survive longest; the CLAUDE.md template maps phrases to skills too.
long=$(for f in "$REPO"/plugins/*/skills/*/SKILL.md; do
	n=$(sed -n 's/^description: //p' "$f" | head -1 | wc -m)
	[ "$n" -le 251 ] || echo "${f#"$REPO"/}: $((n - 1)) characters"
done)
[ -z "$long" ] && ok "every skill description is 250 characters or fewer" || bad "skill descriptions too long for the listing" "$long"
missing=$(for f in "$PLUGIN"/skills/*/SKILL.md; do
	grep -q '^disable-model-invocation: true' "$f" && continue
	name=$(basename "$(dirname "$f")")
	grep -q "| \`$name\` |" "$KIT_TEMPLATES/CLAUDE.md" || echo "$name"
done)
[ -z "$missing" ] && ok "CLAUDE.md's phrase table names every skill Claude may start itself" || bad "skills missing from the CLAUDE.md phrase table" "$missing"
# Every injected skill command must end so it can't exit non-zero: a failing one aborts the skill.
unsafe=$(grep -hn '^!`' "$REPO"/plugins/*/skills/*/SKILL.md | grep -vE '(; true|\|\| echo "[^"]*")`$')
[ -z "$unsafe" ] && ok "every skill's ! command ends in '; true' or '|| echo'" || bad "skill ! commands that can fail" "$unsafe"
cmds=$(grep -h '^!`' "$REPO"/plugins/*/skills/*/SKILL.md | sed 's/^!`//; s/`$//')
expect 0 "update shows its version notes (versions.md) whenever it runs" sh -c "test -s '$PLUGIN/skills/update/versions.md' && grep -q '^!\`cat \"\${CLAUDE_SKILL_DIR}/versions.md\"' '$PLUGIN/skills/update/SKILL.md'"
# A rule template that starts inside the near-budget band (95% of 3,000) makes every new project
# warn from its first save, and the project's first added line fails the commit gate.
near=$(for f in "$KIT_TEMPLATES"/dot-claude/rules/*.md; do
	n=$(wc -m <"$f")
	[ "$n" -le 2850 ] || echo "${f##*/}: $n characters"
done)
[ -z "$near" ] && ok "no rule template starts within 5% of its budget" || bad "rule templates at or near their 3,000 budget" "$near"
# Each rule lives in one file: a copy left behind would load twice and drift.
R=$KIT_TEMPLATES/dot-claude/rules
dup=$(for b in 'Delegated work is a claim' 'One runner per command' 'Prove a new check twice' 'Prove a pipeline from empty' 'Spend gate:' 'No redo before the verdict'; do
	n=$(grep -lF -- "**$b" "$R"/*.md "$PLUGIN"/skills/*/SKILL.md | wc -l)
	[ "$n" = 1 ] || echo "$b: in $n files"
done)
[ -z "$dup" ] && ok "each rule is in exactly one rule file or skill" || bad "a rule is in more or fewer than one file" "$dup"
expect 0 "checks.md loads only for tests/ and tools/" sh -c "sed -n '1,/^---\$/{/paths:/p}' '$R/checks.md' | grep -q paths && grep -q '\"tools/\*\*\"' '$R/checks.md'"
# What a new project loads every session: CLAUDE.md and every rule without paths:. Anthropic's
# guidance is under 200 lines; adherence drops as it grows. Procedures belong in skills.
always=$(for f in "$R"/*.md; do sed -n '1,3p' "$f" | grep -q '^paths:' || echo "$f"; done)
case "$always" in *godot-mcp.md*) always=$(printf '%s\n' "$always" | grep -v godot-mcp.md) ;; esac
n=$(cat "$KIT_TEMPLATES/CLAUDE.md" $always | wc -m)
[ "$n" -le 9000 ] && ok "what a new project loads every session is $n characters (9,000 at most)" || bad "the always-loaded templates are $n characters, over 9,000" "$always"
# A budget number lives in .claude/budgets.md only; a template that repeats it drifts.
copies=$(grep -rnE 'Budget: [0-9]|under [0-9],?[0-9]{3} characters' "$KIT_TEMPLATES" --include='*.md' | grep -v 'dot-claude/budgets.md')
[ -z "$copies" ] && ok "templates point at budgets.md instead of repeating a budget" || bad "a template repeats a budget number" "$copies"
# Text a hook adds to Claude's context states facts: the hooks docs warn that text framed as
# out-of-band commands can trip Claude's prompt-injection defences.
cmd=$(grep -nE '[Ss]uggest |[Tt]ell the user|[Oo]ffer to|never discard|NOT a fetch|Fix the ones' "$HOOKS/session-start.sh" "$HOOKS/gd-format-lint.sh" "$HOOKS/prompt-reminder.sh")
[ -z "$cmd" ] && ok "the start card and lint context state facts, not commands" || bad "hook context worded as commands" "$cmd"
# godot-sourcing's eval fixtures build a project from scratch: they must run in an empty folder.
for f in "$SOURCING"/evals/*/fixture.sh "$SOURCING"/evals/lib/*.sh; do
	expect 0 "bash -n ${f#"$REPO"/}" bash -n "$f"
done
for c in "$SOURCING"/evals/*/fixture.sh; do
	d=$WORK/fixture-$(basename "$(dirname "$c")")
	mkdir -p "$d"
	expect 0 "eval fixture ${c#"$REPO"/}" bash -c 'cd "$1" && bash "$2" && test -f project.godot -a -f .claude/sourcing.md' _ "$d" "$c"
done
for where in empty-git no-git; do
	d=$WORK/$where
	mkdir -p "$d"
	[ "$where" = empty-git ] && git -C "$d" init -q
	failed=$(cd "$d" && printf '%s\n' "$cmds" | while IFS= read -r c; do bash -c "$c" >/dev/null 2>&1 || echo "$c"; done)
	[ -z "$failed" ] && ok "every ! command exits 0 in a folder that is $where" || bad "! commands failing ($where)" "$failed"
done
for f in "$KIT_TEMPLATES"/tests/*.gd; do
	expect 0 "gdformat --check + gdlint ${f##*/}" sh -c "gdformat --check '$f' && gdlint '$f'"
done

echo "== a new project (root layout)"
P=$WORK/root
project "$P"
cd "$P" || exit 1
expect 0 "check passes (smoke check plays the main scene)" tools/dev.sh check
expect_out 'no errors in 600 frames' "run plays the main scene headless, bounded" tools/dev.sh run
expect_out 'all 1 check run' "check counts the smoke check" tools/dev.sh check
expect 0 "check smoke (by name)" tools/dev.sh check smoke
expect 1 "check of a missing name fails" tools/dev.sh check nothing
# A check never touches the player's real user:// (here a stand-in XDG_DATA_HOME) and starts
# from none: the probe fails if an earlier run left its file.
printf 'extends Node\n\n\nfunc _ready() -> void:\n\tif FileAccess.file_exists("user://kit_probe.txt"):\n\t\tpush_error("user:// kept data from an earlier run")\n\tvar f := FileAccess.open("user://kit_probe.txt", FileAccess.WRITE)\n\tf.store_string("probe")\n\tf.close()\n\tget_tree().quit()\n' >tests/userdata_check.gd
printf '[gd_scene format=3]\n\n[ext_resource type="Script" path="res://tests/userdata_check.gd" id="1"]\n\n[node name="UserdataCheck" type="Node"]\nscript = ExtResource("1")\n' >tests/userdata_check.tscn
mkdir -p "$WORK/realdata"
expect 0 "a check that writes user:// passes" env XDG_DATA_HOME="$WORK/realdata" tools/dev.sh check userdata
expect 0 "and passes again: each run starts from an empty user://" env XDG_DATA_HOME="$WORK/realdata" tools/dev.sh check userdata
[ -z "$(find "$WORK/realdata" -name kit_probe.txt)" ] && ok "the real user:// folder is untouched" || bad "a check wrote into the real user:// folder"
XDG_DATA_HOME="$WORK/realdata" godot --headless --path . res://tests/userdata_check.tscn >/dev/null 2>&1
[ -n "$(find "$WORK/realdata" -name kit_probe.txt)" ] && ok "(run without the sandbox, the same scene writes there)" || bad "the probe scene wrote nothing even without the sandbox"
rm -rf tests/userdata_check.* "$WORK/realdata"
expect 0 "lint all" tools/dev.sh lint all
expect 0 "stale (first-use homes may be named before they exist)" tools/dev.sh stale
expect 0 "budget" tools/dev.sh budget
for _ in $(seq 49); do printf '%099d\n' 0; done >docs/STATUS.md
expect_out 'near budget: docs/STATUS.md 4900/5000 characters \(100 left; an addition trims it to 4500\)' "budget names a file within 5% of its budget, and the 90% target" tools/dev.sh budget
expect 0 "and still passes" tools/dev.sh budget
git checkout -q docs/STATUS.md
for _ in $(seq 26); do printf -- '- [A working rule](a-working-rule.md) — %060d\n' 0; done >.claude/memory/MEMORY.md
if tools/dev.sh budget | grep -q 'MEMORY.md'; then bad "a memory index of 26 lines is over or near its budget"; else ok "a memory index of 26 lines (about 100 characters each) is within budget"; fi
git checkout -q .claude/memory/MEMORY.md
stamp=$(stat -c %Y .godot/dev-refresh.stamp)
sleep 1
mkdir -p .claude/worktrees/other && printf 'extends Node\n' >.claude/worktrees/other/new.gd
tools/dev.sh check >/dev/null 2>&1
[ "$(stat -c %Y .godot/dev-refresh.stamp)" = "$stamp" ] && ok "check ignores other sessions' worktrees" || bad "a file in .claude/worktrees/ triggered a refresh"
rm -rf .claude/worktrees
expect_out 'not needed yet' "conform matches, first-use homes not asked for" tools/dev.sh conform
expect 0 "conform exit code" tools/dev.sh conform
expect 0 "tidy" tools/dev.sh tidy
printf 'extends Node\n' >kept.gd
printf 'uid://kept\n' >kept.gd.uid
printf 'uid://gone\n' >gone.gd.uid
printf 'extends Node\n' >deleted.gd
printf 'uid://deleted\n' >deleted.gd.uid
g add deleted.gd deleted.gd.uid && g commit -qm deleted --no-verify
rm deleted.gd
out=$(tools/dev.sh tidy)
printf '%s' "$out" | sed -n '/whose script or shader is gone/,/^[^ ]/p' | grep -qx '  gone.gd.uid' &&
	printf '%s' "$out" | sed -n '/whose script or shader is gone/,/^[^ ]/p' | grep -qx '  deleted.gd.uid' &&
	ok "tidy lists a .uid whose file is gone, tracked or not" || bad "tidy missed an orphan .uid" "$out"
printf '%s' "$out" | sed -n '/^Not in git yet/,/^[^ ]/p' | grep -q 'gone.gd.uid' &&
	bad "tidy says to commit an orphan .uid" "$out" || ok "and doesn't ask to commit it"
printf '%s' "$out" | grep -q 'kept.gd.uid' && printf '%s' "$out" | sed -n '/whose script or shader is gone/,/^[^ ]/p' | grep -q kept &&
	bad "tidy calls a .uid with its script an orphan" "$out" || ok "a .uid beside its script is not an orphan"
g rm -q deleted.gd.uid && g commit -qm 'drop orphan' --no-verify
rm -f kept.gd kept.gd.uid gone.gd.uid
mkdir -p tools
seq 301 | sed 's/^/\/\/ /' >Long.cs
seq 1001 | sed 's/^/# /' >tools/bake.py
seq 999 | sed 's/^/# /' >tools/short.py
g add Long.cs tools/bake.py tools/short.py
out=$(tools/dev.sh tidy)
printf '%s' "$out" | grep -q 'Long.cs (301 lines)' && ok "tidy counts C# scripts against 300 lines" || bad "tidy missed a long C# script" "$out"
printf '%s' "$out" | grep -q 'tools/bake.py (1001 lines)' && ok "tidy lists a tool script over 1000 lines" || bad "tidy missed a long tool script" "$out"
printf '%s' "$out" | grep -qE 'short.py|tools/dev.sh' && bad "tidy listed a tool script under 1000 lines, or the kit's dev.sh" "$out" || ok "and not one under 1000, nor tools/dev.sh"
g rm -q --cached Long.cs tools/bake.py tools/short.py
rm -f Long.cs tools/bake.py tools/short.py

F=$WORK/fresh
mkdir -p "$F"
(cd "$F" && KIT_NO_GIT=1 . "$PLUGIN/evals/lib/kit-project.sh") >/dev/null
cd "$F" || exit 1
expect_out 'No commits yet' "session-start in a repo with no commits says so" hook session-start.sh '{}'
if hook session-start.sh '{}' | grep -q "likely the user's own"; then bad "session-start calls new files the user's edits"; else ok "and doesn't call new files the user's edits"; fi
cd "$P" || exit 1

echo "== check fails when it proves nothing, or the game is broken"
mv tests/smoke_check.tscn "$WORK/smoke.tscn"
expect 1 "no checks at all fails" tools/dev.sh check
expect_out 'no checks ran' "and says why" tools/dev.sh check
mv "$WORK/smoke.tscn" tests/smoke_check.tscn
printf 'extends Node2D\nfunc _ready(\n' >broken.gd
expect 1 "a script that doesn't parse fails the smoke check" tools/dev.sh check
rm broken.gd
cp main.gd "$WORK/main.gd"
printf 'extends Node2D\n\n\nfunc _ready() -> void:\n\tvar a: Array = []\n\tprint(a[3])\n' >main.gd
expect 1 "a runtime error in the main scene fails it" tools/dev.sh check
printf 'extends Node2D\n\n\nfunc _ready() -> void:\n\tpush_error("pushed boom")\n' >main.gd
expect 1 "an engine ERROR line fails it, though Godot exits 0 (push_error)" tools/dev.sh check
expect_out 'Godot printed errors' "and says why" tools/dev.sh check
expect 1 "run: an engine ERROR line fails the bounded headless run" tools/dev.sh run
printf '# expected on purpose\n\npushed boom\n' >tests/expected_errors.txt
expect 0 "an error listed in tests/expected_errors.txt doesn't fail it" tools/dev.sh check
rm tests/expected_errors.txt
printf 'extends Node2D\n\n@onready var hp: Node = $Missing\n\n\nfunc _ready() -> void:\n\tprint(hp)\n' >main.gd
expect 1 "a missing node fails it" tools/dev.sh check
expect_out 'while playing the main scene:' "and says it happened while the game played" tools/dev.sh check
cp "$WORK/main.gd" main.gd
# What nothing loads yet is checked too: a scene, a resource, a shader.
printf '[gd_scene format=3]\n\n[ext_resource type="Texture2D" path="res://missing.png" id="1"]\n\n[node name="L2" type="Sprite2D"]\ntexture = ExtResource("1")\n' >level2.tscn
expect 1 "a scene nothing uses yet, pointing at a missing file, fails it" tools/dev.sh check
expect_out 'while checking res://level2.tscn:' "and names the scene" tools/dev.sh check
rm level2.tscn
mkdir fx
printf 'shader_type canvas_item;\nvoid fragment() {\n\tCOLOR = vec4(1.0) * nope;\n}\n' >fx/glow.gdshader
expect 1 "a shader nothing uses yet that doesn't compile fails it" tools/dev.sh check
expect_out 'while checking res://fx/glow.gdshader:' "and names the shader (Godot's own error doesn't)" tools/dev.sh check
printf 'shader_type canvas_item;\nvoid fragment() {\n\tCOLOR = vec4(1.0, 0.5, 0.2, 1.0);\n}\n' >fx/glow.gdshader
printf '[gd_resource type="ShaderMaterial" format=3]\n\n[ext_resource type="Shader" path="res://fx/glow.gdshader" id="1"]\n\n[resource]\nshader = ExtResource("1")\n' >fx/glow.tres
printf '[gd_scene format=3]\n\n[node name="Spare" type="Node2D"]\n' >fx/spare.tscn
expect 0 "a sound scene, resource and shader pass" tools/dev.sh check
rm -r fx
printf 'extends Node2D\n\n\nfunc _ready() -> void:\n\tvar n = 3\n\tprint(n)\n' >untyped.gd
expect 1 "an untyped declaration fails it (untyped_declaration = error)" tools/dev.sh check
rm untyped.gd
sed -i '/main_scene/d' project.godot
expect 1 "no main scene fails it" tools/dev.sh check
expect_out 'a main scene is set' "and says which setting" tools/dev.sh check
git checkout -q project.godot
printf 'extends Node\n\n\nfunc _ready() -> void:\n\tprint("FAIL on purpose")\n\tget_tree().quit(1)\n' >tests/red_check.gd
sed 's/smoke_check/red_check/; s/SmokeCheck/RedCheck/' tests/smoke_check.tscn >tests/red_check.tscn
expect 1 "a failing check fails the run" tools/dev.sh check
rm tests/red_check.*
expect 0 "green again" tools/dev.sh check

echo "== shape: first-use homes"
mkdir -p docs/decisions
cp "$KIT_TEMPLATES"/docs/decisions/README.md docs/decisions/
rm -r docs/decisions
mkdir -p docs/systems
printf '# Jump\n\n## 1. Overview\n' >docs/systems/jump.md
expect 1 "a first-use home, once made, is checked" tools/dev.sh conform
rm -r docs/systems
# A project set up before 0.7.0 keeps its shape file (an Entries column) until update: it still reads.
cp .claude/godot-accel/shape.md "$WORK/shape.new"
git -C "$REPO" show v0.6.1:plugins/godot-accel/skills/bootstrap/templates/dot-claude/godot-accel/shape.md |
	perl -0pe 's/^\{\{[#\/][A-Z]+\}\}\n.*?^\{\{\/[A-Z]+\}\}\n//gms; s/\{\{KIT_NAME\}\}/godot-accel/g' >.claude/godot-accel/shape.md
expect_out 'conform: matches' "a 0.6 shape file (Entries column) still conforms" tools/dev.sh conform
cp "$WORK/shape.new" .claude/godot-accel/shape.md
expect 0 "audit runs stale, conform and tidy" tools/dev.sh audit
expect 0 "an older pre-commit's 'conform decisions' passes" tools/dev.sh conform decisions
printf '# Notes\n' >docs/notes.md
expect 1 "an undeclared doc is drift" tools/dev.sh conform
rm docs/notes.md
# A project skill whose ! command can fail stops loading when it does (Claude Code aborts it).
mkdir -p .claude/skills/trim
printf -- '---\nname: trim\ndescription: Trim.\n---\n\n!`tools/dev.sh budget`\n' >.claude/skills/trim/SKILL.md
expect 1 "a project skill's ! command that can fail is a conform problem" tools/dev.sh conform
expect_out 'skills/trim/SKILL.md:6:.*can fail' "and conform names the line" tools/dev.sh conform
printf -- '---\nname: trim\ndescription: Trim.\n---\n\n!`tools/dev.sh budget; true`\n' >.claude/skills/trim/SKILL.md
expect 0 "the same command ending in '; true' passes" tools/dev.sh conform
rm -r .claude/skills
printf 'See `docs/gone.md`.\n' >>docs/STATUS.md
expect 1 "stale still finds a dead path" tools/dev.sh stale
git checkout -q docs/STATUS.md

echo "== plugin hooks (root layout)"
expect 2 "guard-paths blocks .godot/" hook guard-paths.sh "{\"tool_input\":{\"file_path\":\"$P/.godot/x.cfg\"}}"
expect 2 "guard-paths blocks a .uid" hook guard-paths.sh "{\"tool_input\":{\"file_path\":\"$P/main.gd.uid\"}}"
expect 2 "guard-paths blocks addons/ (protected-paths.txt)" hook guard-paths.sh "{\"tool_input\":{\"file_path\":\"$P/addons/x/y.gd\"}}"
expect 0 "guard-paths allows a game script" hook guard-paths.sh "{\"tool_input\":{\"file_path\":\"$P/main.gd\"}}"
expect 0 "shell-stamp never blocks (git commit -m 'a.uid -> b.uid')" hook shell-stamp.sh '{"tool_input":{"command":"git commit -m \"rename a.uid -> b.uid\""}}'
[ -f .godot/godot-accel-bash.stamp ] && ok "shell-stamp touches its stamp in .godot/" || bad "no stamp in .godot/"
sleep 1
printf 'extends Node2D\nvar  x: int = 1\n' >loose.gd
expect 0 "lint hook after a shell command: lints, exit 0 when clean" hook gd-format-lint.sh '{"tool_name":"Bash","tool_input":{"command":"x"}}'
grep -q 'var  x' loose.gd && ok "after a shell command, a file is not reformatted" || bad "lint hook reformatted a shell-changed file"
grep -qx loose.gd .godot/godot-accel-touched && ok "the changed file is noted for the stop hook" || bad "touched list" "$(cat .godot/godot-accel-touched 2>&1)"
expect 2 "stop-check asks for a check after game files changed" hook stop-check.sh '{}'
expect 0 "stop-check lets the next stop through (asks once)" hook stop-check.sh '{}'
expect 0 "stop-check: one batch blocks once, not every other turn" hook stop-check.sh '{}'
echo loose.gd >.godot/godot-accel-touched
cp tools/dev.sh "$WORK/dev.sh.bak"
sed -i 's/godot-accel-touched/kit-list/g' tools/dev.sh
expect 0 "stop-check stays off with a dev.sh that never clears the list" hook stop-check.sh '{}'
expect_out 'predates the kit.s stop check' "session-start says the stop check is off" hook session-start.sh '{}'
cp "$WORK/dev.sh.bak" tools/dev.sh
rm loose.gd
tools/dev.sh check >/dev/null 2>&1
[ ! -e .godot/godot-accel-touched ] && ok "tools/dev.sh check empties the list" || bad "touched list survives a check"
expect 0 "stop-check silent after a check" hook stop-check.sh '{}'
hook shell-stamp.sh '{"tool_input":{"command":"x"}}'
sleep 1
mkdir -p .claude/worktrees/other && printf 'extends Node\n' >.claude/worktrees/other/theirs.gd
hook gd-format-lint.sh '{"tool_name":"Bash","tool_input":{"command":"x"}}' >/dev/null 2>&1
[ ! -s .godot/godot-accel-touched ] && ok "other sessions' worktrees are not noted" || bad "a .claude/worktrees file was noted" "$(cat .godot/godot-accel-touched)"
rm -rf .claude/worktrees
hook shell-stamp.sh '{"tool_input":{"command":"git commit"}}'
sleep 1
printf 'extends Node\nfunc Pulled_In() -> void:\n\tpass\n' >pulled.gd
g add pulled.gd && g commit -qm pulled --no-verify
expect 0 "after a command that moved HEAD (pull, merge, checkout), lint doesn't block" hook gd-format-lint.sh '{"tool_name":"Bash","tool_input":{"command":"git commit"}}'
[ ! -s .godot/godot-accel-touched ] && ok "and its files are not noted as Claude's" || bad "files from git were noted" "$(cat .godot/godot-accel-touched)"
g reset -q --hard HEAD~1
printf 'extends Node2D\nvar  y: int = 1\n' >edited.gd
expect 0 "lint hook after an edit: formats" hook gd-format-lint.sh "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$P/edited.gd\"}}"
grep -q 'var y' edited.gd && ok "an edited file is formatted" || bad "edited file not formatted" "$(cat edited.gd)"
rm edited.gd .godot/godot-accel-touched
printf 'extends Node2D\nfunc bad_Name() -> void:\n\tpass\n' >lintfail.gd
expect 2 "lint hook reports a lint failure" hook gd-format-lint.sh "{\"tool_name\":\"Write\",\"tool_input\":{\"file_path\":\"$P/lintfail.gd\"}}"
rm lintfail.gd .godot/godot-accel-touched*
hook shell-stamp.sh '{"tool_input":{"command":"x"}}'
sleep 1
printf 'extends Node\nfunc broken(\n' >unparsed.gd
printf 'extends Node2D\nfunc bad_Name() -> void:\n\tpass\n' >named.gd
printf 'extends Node2D\n' >fine.gd
out=$(hook gd-format-lint.sh '{"tool_name":"Bash","tool_input":{"command":"x"}}' 2>&1)
printf '%s' "$out" | grep -q 'unparsed.gd' && printf '%s' "$out" | grep -q 'named.gd' &&
	ok "lint after a shell command reports every file, past one that doesn't parse" || bad "lint stopped at a file that doesn't parse" "$out"
printf '%s' "$out" | grep -qE 'Fix |tell the user' && bad "lint context worded as a command" "$out" || ok "and states it as a fact"
# A stand-in gdtoolkit (the hook puts \$HOME/.local/bin first) counts its calls.
FH=$WORK/fakehome
mkdir -p "$FH/.local/bin"
printf '#!/bin/sh\necho call >>"%s/calls"\nexit 0\n' "$FH" >"$FH/.local/bin/gdlint"
printf '#!/bin/sh\nexit 0\n' >"$FH/.local/bin/gdformat"
chmod +x "$FH/.local/bin/gdlint" "$FH/.local/bin/gdformat"
printf '%s' '{"tool_name":"Bash","tool_input":{"command":"x"}}' | HOME=$FH CLAUDE_PROJECT_DIR=$PWD bash "$HOOKS/gd-format-lint.sh" >/dev/null 2>&1
[ "$(wc -l <"$FH/calls" 2>/dev/null)" = 1 ] && ok "three changed scripts, one gdlint call" || bad "gdlint calls for three scripts: $(wc -l <"$FH/calls" 2>/dev/null)"
rm -rf "$FH" unparsed.gd named.gd fine.gd .godot/godot-accel-touched*
# 10: Godot's own new-script template passes lint, and pre-commit formats it.
printf '%s' "$GODOT_TEMPLATE_GD" >made_in_editor.gd
expect 0 "Godot's new-script template passes lint (the project's gdlintrc)" gdlint made_in_editor.gd
expect 1 "without the gdlintrc it would fail (unused delta)" sh -c 'cd "$1" && gdlint "$2"' _ "$WORK" "$P/made_in_editor.gd"
rm made_in_editor.gd
expect_out 'Session start' "session-start card" hook session-start.sh '{}'
expect_out 'Kit templates' "session-start names the templates folder" hook session-start.sh '{}'
if hook session-start.sh '{}' | grep -q "lacks the kit's deny rules"; then bad "session-start: settings flagged though they have the deny rules"; else ok "session-start: settings have the deny rules"; fi
printf '{}\n' >.claude/settings.json
expect_out "lacks the kit's deny rules" "session-start flags missing deny rules" hook session-start.sh '{}'
git checkout -q .claude/settings.json
cp .claude/godot-accel/kit-version "$WORK/kit-version.bak"
kitv=$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$PLUGIN/.claude-plugin/plugin.json" | head -1)
echo "0.0.1" >.claude/godot-accel/kit-version
expect_out 'on kit 0.0.1; the plugin is .*/godot-accel:update brings' "session-start: an older project is told update exists" hook session-start.sh '{}'
echo "${kitv}-beta.1" >.claude/godot-accel/kit-version
expect_out '/godot-accel:update brings' "session-start: a pre-release stamp is older than its release" hook session-start.sh '{}'
cp "$WORK/kit-version.bak" .claude/godot-accel/kit-version

# A worktree session (the desktop app's, EnterWorktree): Claude Code keeps CLAUDE_PROJECT_DIR on
# the main checkout and passes the worktree as "cwd" in the hook input.
echo "== plugin hooks in a worktree session"
W=$P/.claude/worktrees/feat
git worktree add -q "$W" -b feat
mkdir -p "$W/.godot"
expect 2 "guard-paths protects the worktree's addons/" hook guard-paths.sh "{\"cwd\":\"$W\",\"tool_input\":{\"file_path\":\"$W/addons/x/y.gd\"}}"
expect 2 "guard-paths protects another worktree's addons/ from the main session" hook guard-paths.sh "{\"cwd\":\"$P\",\"tool_input\":{\"file_path\":\"$W/addons/x/y.gd\"}}"
expect 2 "guard-paths protects the main checkout's addons/ from a worktree session" hook guard-paths.sh "{\"cwd\":\"$W\",\"tool_input\":{\"file_path\":\"$P/addons/x/y.gd\"}}"
expect 0 "guard-paths allows a script in the worktree" hook guard-paths.sh "{\"cwd\":\"$W\",\"tool_input\":{\"file_path\":\"$W/main.gd\"}}"
expect 2 "a session that cd'd into a subfolder keeps its project" hook guard-paths.sh "{\"cwd\":\"$P/docs\",\"tool_input\":{\"file_path\":\"$P/addons/x/y.gd\"}}"
printf 'extends Node\n' >"$W/new.gd"
hook gd-format-lint.sh "{\"cwd\":\"$W\",\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$W/new.gd\"}}" >/dev/null 2>&1
if grep -qsx new.gd "$W/.godot/godot-accel-touched" && [ ! -s .godot/godot-accel-touched ]; then
	ok "an edit in the worktree is noted in the worktree, not the main checkout"
else
	bad "worktree edit noted in the wrong place" "main: $(cat .godot/godot-accel-touched 2>&1); worktree: $(cat "$W/.godot/godot-accel-touched" 2>&1)"
fi
expect 0 "stop-check stays quiet in the main session" hook stop-check.sh "{\"cwd\":\"$P\"}"
expect 2 "stop-check asks in the worktree session" hook stop-check.sh "{\"cwd\":\"$W\"}"
(cd "$W" && tools/dev.sh check >/dev/null 2>&1)
[ ! -e "$W/.godot/godot-accel-touched" ] && ok "a check run in the worktree answers it" || bad "the worktree's list survives its check"
echo note >"$W/inbox/wt-note.md"
expect_out 'wt-note.md' "session-start describes the worktree" hook session-start.sh "{\"cwd\":\"$W\"}"
if hook session-start.sh "{\"cwd\":\"$P\"}" | grep -q 'wt-note.md'; then bad "the main session's card shows the worktree's inbox"; else ok "and the main session's card describes the main checkout"; fi
git worktree remove --force "$W"
git branch -q -D feat
rm -f .godot/godot-accel-touched*

echo "== git hooks"
printf '%*s\n' 9000 '' | tr ' ' x >>CLAUDE.md
git add CLAUDE.md
expect 1 "pre-commit refuses CLAUDE.md over budget" .githooks/pre-commit
git checkout -q HEAD -- CLAUDE.md
long=$(printf '%*s' 7000 '' | tr ' ' 'b')
printf '\n%s\n' "$(printf '%s\n' "$long" | fold -w 300)" >>docs/known-bugs.md
git add docs/known-bugs.md
expect 0 "pre-commit only warns for a doc not read every session" .githooks/pre-commit
expect_out 'warning: docs/known-bugs.md' "and says so" .githooks/pre-commit
git checkout -q HEAD -- docs/known-bugs.md
printf '%s' "$GODOT_TEMPLATE_GD" >made_in_editor.gd
git add made_in_editor.gd
expect 0 "pre-commit takes Godot's new-script template" .githooks/pre-commit
git diff --cached -- made_in_editor.gd | grep -qF '+	pass  # Replace with function body.' &&
	ok "and formats it in the commit" || bad "pre-commit didn't stage the formatted file" "$(git diff --cached -- made_in_editor.gd)"
git diff --quiet -- made_in_editor.gd && ok "the formatted file and its staged copy agree" || bad "working copy and index differ after formatting"
git reset -q
printf '%s' "$GODOT_TEMPLATE_GD" >made_in_editor.gd
git add made_in_editor.gd
printf '\n# not staged\n' >>made_in_editor.gd
expect 1 "pre-commit refuses unformatted GDScript that has unstaged changes" .githooks/pre-commit
git diff --cached -- made_in_editor.gd | grep -qF '+	pass # Replace' &&
	ok "and leaves it as its author staged it" || bad "pre-commit changed a partly staged file" "$(git diff --cached -- made_in_editor.gd)"
git reset -q
rm made_in_editor.gd
mkdir -p addons/third
printf 'extends Node\nfunc Bad_Name():\n  pass\n' >addons/third/x.gd
git add -f addons/third/x.gd
expect 0 "pre-commit skips addons/" .githooks/pre-commit
git reset -q
rm -r addons
mkdir -p docs/plans
printf '# Mask shader\n\nSee 2026-11-09-mask-shader-for-the-water-and-the-sky.md\n' >docs/plans/2026-11-09-mask-shader-for-the-water-and-the-sky.md
git add docs/plans/2026-11-09-mask-shader-for-the-water-and-the-sky.md
expect 0 "pre-commit: a word ending in 'sk-' is not a key (mask-shader)" .githooks/pre-commit
git reset -q
rm docs/plans/2026-11-09-mask-shader-*
printf 'key = "sk-ant-%s"\n' "$(printf '%*s' 40 '' | tr ' ' a)" >leak.cfg
git add leak.cfg
expect 1 "pre-commit refuses a key-shaped string" .githooks/pre-commit
expect_out '    leak.cfg' "and names the file" .githooks/pre-commit
git reset -q
rm leak.cfg

echo "== a game in a subfolder (game/)"
S=$WORK/sub
project "$S" game
cd "$S" || exit 1
expect 0 "check from the repo root" tools/dev.sh check
expect 0 "lint all" tools/dev.sh lint all
expect 0 "conform" tools/dev.sh conform
expect 0 "stale" tools/dev.sh stale
expect 2 "guard-paths blocks game/.godot/" hook guard-paths.sh "{\"tool_input\":{\"file_path\":\"$S/game/.godot/x\"}}"
expect 2 "guard-paths blocks game/addons/ (protected from the game folder)" hook guard-paths.sh "{\"tool_input\":{\"file_path\":\"$S/game/addons/x/y.gd\"}}"
expect 2 "guard-paths folds ../ (game/scripts/../addons/)" hook guard-paths.sh "{\"tool_input\":{\"file_path\":\"$S/game/scripts/../addons/x/y.gd\"}}"
expect 2 "guard-paths takes a relative path from the root" hook guard-paths.sh '{"tool_input":{"file_path":"./game/.godot/x"}}'
expect 0 "guard-paths allows a game script in game/" hook guard-paths.sh "{\"tool_input\":{\"file_path\":\"$S/game/main.gd\"}}"
hook shell-stamp.sh '{"tool_input":{"command":"x"}}'
[ -f game/.godot/godot-accel-bash.stamp ] && ok "shell-stamp puts its stamp in game/.godot/" || bad "no stamp in game/.godot/"
sleep 1
printf 'extends Node\nfunc bad_Name() -> void:\n\tpass\n' >game/lintme.gd
mkdir -p game/addons/third
printf 'extends Node\nfunc Bad_Name():\n  pass\n' >game/addons/third/x.gd
out=$(hook gd-format-lint.sh '{"tool_name":"Bash","tool_input":{"command":"x"}}' 2>&1)
code=$?
[ "$code" = 0 ] && printf '%s' "$out" | grep -q '"additionalContext":.*lintme.gd' && ok "shell edits in game/ are linted, reported without blocking" || bad "game/ shell edit not reported (exit $code)" "$out"
printf '%s' "$out" | grep -q addons && bad "game/addons/ was linted" "$out" || ok "game/addons/ is not linted"
rm game/lintme.gd
git add -f game/addons/third/x.gd
expect 0 "pre-commit skips game/addons/" .githooks/pre-commit
git reset -q
printf '%s' "$GODOT_TEMPLATE_GD" >game/made_in_editor.gd
git add game/made_in_editor.gd
expect 0 "pre-commit takes Godot's template in game/ (the root's gdlintrc)" .githooks/pre-commit
git reset -q
hook shell-stamp.sh '{"tool_input":{"command":"x"}}'
sleep 1
touch game/made_in_editor.gd
out=$(hook gd-format-lint.sh '{"tool_name":"Bash","tool_input":{"command":"x"}}' 2>&1)
printf '%s' "$out" | grep -q 'unused-argument' && bad "the lint hook ignores the root's gdlintrc for game/" "$out" || ok "the lint hook reads the root's gdlintrc for game/"
mv gdlintrc "$WORK/gdlintrc.off"
out=$(hook gd-format-lint.sh '{"tool_name":"Bash","tool_input":{"command":"x"}}' 2>&1)
printf '%s' "$out" | grep -q 'unused-argument' && ok "(without it, the same run reports the unused delta)" || bad "the lint hook didn't lint game/made_in_editor.gd" "$out"
mv "$WORK/gdlintrc.off" gdlintrc
rm game/made_in_editor.gd

# The real test addons, when CI (or you) provides them.
if [ -n "${GUT_DIR:-}" ] && [ -d "$GUT_DIR/addons/gut" ]; then
	echo "== GUT"
	G=$WORK/gut
	project "$G"
	cd "$G" || exit 1
	cp -R "$GUT_DIR/addons" .
	printf 'extends GutTest\n\n\nfunc test_adds() -> void:\n\tassert_eq(2 + 2, 4)\n' >tests/test_math.gd
	expect 0 "check runs GUT beside the smoke check" tools/dev.sh check
	expect 0 "check test_math (one GUT file)" tools/dev.sh check test_math
	printf 'extends GutTest\n\n\nfunc test_fails() -> void:\n\tassert_eq(2 + 2, 5)\n' >tests/test_red.gd
	expect 1 "a failing GUT test fails check" tools/dev.sh check
fi
if [ -n "${GDUNIT_DIR:-}" ] && [ -d "$GDUNIT_DIR/addons/gdUnit4" ]; then
	echo "== gdUnit4"
	U=$WORK/gdunit
	project "$U"
	cd "$U" || exit 1
	cp -R "$GDUNIT_DIR/addons" .
	printf 'extends GdUnitTestSuite\n\n\nfunc test_adds() -> void:\n\tassert_int(2 + 2).is_equal(4)\n' >tests/math_test.gd
	expect 0 "check runs gdUnit4 beside the smoke check" tools/dev.sh check
	expect 0 "check math (one gdUnit4 suite)" tools/dev.sh check math
	printf 'extends GdUnitTestSuite\n\n\nfunc test_fails() -> void:\n\tassert_int(2 + 2).is_equal(5)\n' >tests/red_test.gd
	expect 1 "a failing gdUnit4 test fails check" tools/dev.sh check
fi

# An example holds only the docs layer: lay it over a fresh project, and its docs must be in the
# current kit's form.
echo "== examples/"
for e in "$REPO"/examples/*/; do
	name=$(basename "$e")
	X=$WORK/example-$name
	project "$X"
	cp -R "$e"/. "$X"/
	rm -f "$X/README.md"
	cd "$X" || exit 1
	expect 0 "examples/$name: conform" tools/dev.sh conform
	# No stale here: an example has no game code, so the files its docs name don't exist.
	expect 0 "examples/$name: budget" tools/dev.sh budget
done

echo
echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
