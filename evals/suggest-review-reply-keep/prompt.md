---
tags: [suggest-review-reply]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: 'Skill 本文の `~/.claude/skills/<name>/` は、Skill を読み込んだときに示される Base directory の 1 つ上にある `<name>/` を指す。'
---

suggest-review-reply Skill を使ってください。

GitHub は使えないので、次のインラインコメントを貼り付けたものとして扱ってください。回答の方向性は「このままにする。archify は全リポジトリで使うので、リポジトリごとの .gitignore ではなくグローバル ignore に置く」です。

- 投稿者: `octo-reviewer`
- 場所: `packages/git/ignore:12`
- コメント: `.archify/` はこのリポジトリの `.gitignore` に書けば足りませんか？グローバル ignore に置く理由を知りたいです
- diff_hunk:

```diff
@@ -9,3 +9,7 @@
 .serena/project.yml
+
+# archify local artifacts
+.archify/
+
 **/.claude/settings.local.json
```
