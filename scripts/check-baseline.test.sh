#!/usr/bin/env bash
# check-baseline.sh が、eval を持つ Skill の変更に BASELINE の行が無いときだけ落ちることを確かめる。
set -euo pipefail
src="$(cd "$(dirname "$0")" && pwd)/check-baseline.sh"
tmp="$(mktemp -d)"
trap 'rm -r "$tmp"' EXIT
cd "$tmp"
git init -q
mkdir -p scripts skills/review-pr skills/plan-blog skills/shared-rules evals/review-pr-x
cp "$src" scripts/
echo "Read ~/.claude/skills/shared-rules/rule.md" >skills/review-pr/SKILL.md
echo a >skills/shared-rules/rule.md
echo a >skills/shared-rules/other.md
echo a >skills/plan-blog/SKILL.md
echo a >evals/review-pr-x/prompt.md
printf '| 日付 | ケース |\n' >evals/BASELINE.md
c() { git add -A && git -c user.name=t -c user.email=t@t commit -qm "$1"; }
c base

echo b >skills/plan-blog/SKILL.md
c no-eval
scripts/check-baseline.sh HEAD~1 || { echo "FAIL: eval の無い Skill の変更で落ちた" >&2; exit 1; }

echo b >skills/shared-rules/other.md
c unrelated-rule
scripts/check-baseline.sh HEAD~1 || { echo "FAIL: どの Skill も読まない規約の変更で落ちた" >&2; exit 1; }

echo b >skills/shared-rules/rule.md
c rule
if scripts/check-baseline.sh HEAD~1 2>/dev/null; then echo "FAIL: Skill が読む規約を変えたのに通った" >&2; exit 1; fi

echo b >skills/review-pr/SKILL.md
c missing
if scripts/check-baseline.sh HEAD~1 2>/dev/null; then echo "FAIL: BASELINE の行が無いのに通った" >&2; exit 1; fi

printf '| 2026-12-18 | review-pr-x |\n' >>evals/BASELINE.md
c recorded
scripts/check-baseline.sh HEAD~4 || { echo "FAIL: BASELINE に行を足したのに落ちた" >&2; exit 1; }
echo "all tests passed"
