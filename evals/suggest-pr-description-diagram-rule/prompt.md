---
tags: [suggest-pr-description]
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: 'Skill 本文の `~/.claude/skills/<name>/` は、Skill を読み込んだときに示される Base directory の 1 つ上にある `<name>/` を指す。'
---

suggest-pr-description Skill を使ってください。

git リポジトリと GitHub は使えず、プロジェクトの PR テンプレートもありません。次の差分を、既定ブランチに対する新規 PR の変更として扱ってください。

```diff
diff --git a/skills/shared-rules/references/conventions/diagram-rule.md b/skills/shared-rules/references/conventions/diagram-rule.md
index 78a8c8d..08b38ce 100644
--- a/skills/shared-rules/references/conventions/diagram-rule.md
+++ b/skills/shared-rules/references/conventions/diagram-rule.md
@@ -6,7 +6,8 @@ PR・ADR など、レビューや判断のために読む文書に図を添え

 PR は、コードや設定の挙動を変えるなら図を 1 つ以上入れる。レビュアーが差分から変更の全体像を組み立て直さずに済むようにするためである。迷ったら入れる。次の PR には入れない。

-- typo の修正、文言・コメント・ドキュメントだけの変更
+- typo の修正、文言・コメントだけの変更
+- 挙動が変わらないドキュメントだけの変更。Skill や規約のように、読んだ人やエージェントの作業が変わる文書は含めない
 - 依存の更新、フォーマット・lint の修正だけの変更
 - テストだけの変更
 - 1 つの関数の中で閉じた修正で、呼び出し元から見た入出力も流れも変わらない
```
