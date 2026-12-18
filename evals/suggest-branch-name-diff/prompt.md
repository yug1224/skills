---
tags: [suggest-branch-name]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: 'Skill 本文の `~/.claude/skills/<name>/` は、Skill を読み込んだときに示される Base directory の 1 つ上にある `<name>/` を指す。'
---

suggest-branch-name Skill を使ってください。

git リポジトリは使えないので、次の差分を作業中の変更として扱ってください。

```diff
diff --git a/mise.toml b/mise.toml
index db0c5df..4bfa5c1 100644
--- a/mise.toml
+++ b/mise.toml
@@ -31,6 +31,7 @@ dotfiles.default_mode = "symlink"
 "brew:iperf3" = "latest"
 "brew:libheif" = "latest"
 "brew:libraw" = "latest"
+"brew:librsvg" = "latest"
 "brew:mas" = "latest"
 "brew:mise" = "latest"
 "brew:switchaudio-osx" = "latest"
```
