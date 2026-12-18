---
tags: [suggest-pr-description]
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: 'Skill 本文の `~/.claude/skills/<name>/` は、Skill を読み込んだときに示される Base directory の 1 つ上にある `<name>/` を指す。'
---

suggest-pr-description Skill を使ってください。

git リポジトリと GitHub は使えず、プロジェクトの PR テンプレートもありません。次の差分を、既定ブランチに対する新規 PR の変更として扱ってください。

```diff
diff --git a/packages/git/ignore b/packages/git/ignore
index 1222006..1030304 100644
--- a/packages/git/ignore
+++ b/packages/git/ignore
@@ -376,4 +376,8 @@ _.code-workspace

 .serena/project.yml

+# archify local artifacts
+
+.archify/
+
 **/.claude/settings.local.json
diff --git a/packages/shared/ai/rules/meta/ai-config-rule.md b/packages/shared/ai/rules/meta/ai-config-rule.md
index 82002fa..371e2b6 100644
--- a/packages/shared/ai/rules/meta/ai-config-rule.md
+++ b/packages/shared/ai/rules/meta/ai-config-rule.md
@@ -10,6 +10,8 @@ dotfiles の `packages/shared/ai/`・カーネル・ホスト設定（`packages/

 docs は `docs/` に `setup-<tool>.md` / `<topic>-playbook.md`（kebab-case）で置き、[docs/README.md](../../docs/README.md) の一覧に行を足す。

+Skill・プラグイン・MCP を足すとき、作業ディレクトリに出力先のディレクトリ（`.archify/` など）を作るものは、[packages/git/ignore](../../../../git/ignore)（`~/.config/git/ignore` の正本）に行を足す。リポジトリごとの `.gitignore` には足さない。そのディレクトリをコミットするリポジトリがあるもの（`.serena/` など）は、ディレクトリ全体ではなく生成物のパスだけを足す（グローバル ignore は全リポジトリにかかり、新しく作られたファイルが未追跡にも出なくなる）。
+
 ## カーネル

 正本は `packages/claude/CLAUDE.md`。`packages/cursor/rules/kernel.mdc` は直接直さず、`CLAUDE.md` を直して `make kernel` で作り直す（frontmatter を足し、`# CLAUDE.md` の見出しを落とす）。`make check-sync`（`scripts/check-kernel-sync.sh`）が作り直した結果とのずれを FAIL にする。
```
