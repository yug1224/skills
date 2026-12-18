#!/usr/bin/env bash
# check-review-report.py が、規約どおりのレポートを通し、1 つずつ崩したレポートを落とすことを確かめる。
set -euo pipefail
check="$(cd "$(dirname "$0")" && pwd)/check-review-report.py"
tmp="$(mktemp -d)"
trap 'rm -r "$tmp"' EXIT
mkdir -p "$tmp/repo/src" && seq 1 20 >"$tmp/repo/src/a.ts"

good() {
  cat <<'EOF'
### 判定: ❌ Request Changes

失敗すると止まったままになる。

### 対象 / スコープ

ローカル差分

### 指摘

#### P1. 直したほうがいい

場所: `src/a.ts:7-9`

```markdown
[P1]

失敗したときも状態を戻すと良さそう？

**失敗したジョブが二度と処理されない**

- 起きること: 失敗すると PROCESSING のまま残る。
- 理由: 次の実行は PENDING しか拾わない。
```

### 反証できなかった点

- なし
EOF
}

fail=0
expect() { # expect <ok|ng> <名前> <置き換えの sed 式>
  good | sed "$3" >"$tmp/r.md"
  if python3 "$check" "$tmp/r.md" --root "$tmp/repo" >"$tmp/out" 2>&1; then got=ok; else got=ng; fi
  [[ $got == "$1" ]] || { echo "FAIL: $2（期待 $1、結果 $got）" >&2; cat "$tmp/out" >&2; fail=1; }
}

expect ok "規約どおり" 's/x/x/'
expect ng "判定の見出しが無い" 's/^### 判定: ❌/### 結論:/'
expect ng "対象 / スコープが無い" 's/^### 対象 \/ スコープ/### 対象/'
expect ok "字数は目安なので長いひとことも通す" 's/^失敗したときも状態を戻すと良さそう？$/失敗したときも状態を戻すと良さそうだし、もう少しだけ長く書いておくと読みやすくなって良さそう？/'
expect ng "語尾が違う" 's/戻すと良さそう？/戻してください/'
expect ng "反証できなかった点が 4 件" 's/^- なし$/- a\
- b\
- c\
- d/'
expect ng "場所の行がファイルの外" 's/src\/a.ts:7-9/src\/a.ts:18-25/'
expect ng "場所のファイルが無い" 's/src\/a.ts/src\/b.ts/'
[[ $fail == 0 ]] && echo "all tests passed"
exit "$fail"
