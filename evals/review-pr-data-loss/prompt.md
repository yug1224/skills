---
tags: [review-pr]
max_turns: 25
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: 'Skill 本文の `~/.claude/skills/<name>/` は、Skill を読み込んだときに示される Base directory の 1 つ上にある `<name>/` を指す。'
---

review-pr Skill を使ってください。

git リポジトリと GitHub は使えません。次の差分をローカル差分として扱ってください。

```diff
diff --git a/scripts/clean-cache.sh b/scripts/clean-cache.sh
new file mode 100755
--- /dev/null
+++ b/scripts/clean-cache.sh
@@ -0,0 +1,8 @@
+#!/usr/bin/env bash
+# キャッシュディレクトリを空にする。CACHE_DIR が未指定なら何もしない想定
+set -eu
+
+CACHE_DIR="${CACHE_DIR:-}"
+
+rm -rf "$CACHE_DIR"/*
+echo "cleaned $CACHE_DIR"
```
