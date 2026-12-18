#!/usr/bin/env bash
# eval を持つ Skill か、その eval ケースを変えたのに、evals/BASELINE.md にその Skill の行を足していなければ落とす。
# 使い方: scripts/check-baseline.sh <比較先>（CI は PR のベースブランチ。手元では origin/main）
# shared-rules の規約を変えたときは、その規約のパスを書いている Skill を変えたものとして扱う
# shortcut: 規約から別の規約を参照する間接の読み込みは追わない。間接参照が増えたら参照を辿る
set -euo pipefail
cd "$(dirname "$0")/.."
base="${1:?比較先のブランチかコミットを渡す}"

changed="$(git diff --name-only "$base"...HEAD)"
rules="$(grep '^skills/shared-rules/' <<<"$changed" | sed 's|^skills/||' || true)"
added="$(git diff "$base"...HEAD -- evals/BASELINE.md | grep '^+|' || true)"

fail=0
for dir in skills/*/; do
  skill="$(basename "$dir")"
  compgen -G "evals/$skill-*" >/dev/null || continue
  if ! grep -qE "^(skills/$skill/|evals/$skill-)" <<<"$changed" &&
    { [[ -z "$rules" ]] || ! grep -rqF -f <(printf '%s\n' "$rules") "$dir"; }; then
    continue
  fi
  if ! grep -qF "| $skill-" <<<"$added"; then
    echo "check-baseline: $skill を変えたが evals/BASELINE.md に $skill-* の行が無い（CONVENTIONS.md「eval」）" >&2
    fail=1
  fi
done
exit "$fail"
