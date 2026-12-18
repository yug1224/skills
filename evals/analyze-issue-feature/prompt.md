---
tags: [analyze-issue]
max_turns: 25
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: 'Skill 本文の `~/.claude/skills/<name>/` は、Skill を読み込んだときに示される Base directory の 1 つ上にある `<name>/` を指す。'
---

analyze-issue Skill を使ってください。質疑なしで、推奨案で実装プランまで埋め、調査・方針と実装プランを最後の 1 通にまとめて出してください。

課題: 次の scripts/clean-cache.sh に、消す対象を表示するだけで消さない `--dry-run` を足したい。

```bash
#!/usr/bin/env bash
set -eu
CACHE_DIR="${CACHE_DIR:?CACHE_DIR is required}"
rm -rf "$CACHE_DIR"/*
echo "cleaned $CACHE_DIR"
```

リポジトリは手元に無いので、テストの実行はできません。
