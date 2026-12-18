#!/usr/bin/env bash
# check-skills.sh が違反を見つけ、正しい Skill を通すことを確かめる。
set -euo pipefail
check="$(cd "$(dirname "$0")" && pwd)/check-skills.sh"
tmp="$(mktemp -d)"
trap 'rm -r "$tmp"' EXIT

skill() { # skill <repo> <name> <description> [本文]
  mkdir -p "$tmp/$1/skills/$2"
  printf -- '---\nname: %s\ndescription: %s\n---\n%s\n' "$2" "$3" "${4:-}" >"$tmp/$1/skills/$2/SKILL.md"
}

skill good suggest-foo '何かを提案する。何かがほしいときに使う' 'Read `~/.claude/skills/suggest-foo/SKILL.md` と `~/.claude/skills/yomiyasu/SKILL.md` と `~/.claude/skills/local-rules/references/x.md`'
skill good shared-rules '規約の置き場'
"$check" "$tmp/good" || { echo "FAIL: 正しい Skill が落ちた" >&2; exit 1; }

skill bad write-foo '何かを書く'
skill bad suggest-bar '何かを提案する。ほしいときに使う' 'Read `~/.claude/skills/suggest-bar/missing.md` と `~/.claude/skills/nothing/SKILL.md`'
out="$("$check" "$tmp/bad" 2>&1)" && { echo "FAIL: 違反が通った" >&2; exit 1; }
for want in '動詞が' 'ときに使う」がない' 'suggest-bar/missing.md がない' 'nothing/SKILL.md の Skill がない'; do
  grep -qF "$want" <<<"$out" || { echo "FAIL: 「$want」が出ない: $out" >&2; exit 1; }
done
echo "all tests passed"
