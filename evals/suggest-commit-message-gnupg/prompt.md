---
tags: [suggest-commit-message]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: 'Skill 本文の `~/.claude/skills/<name>/` は、Skill を読み込んだときに示される Base directory の 1 つ上にある `<name>/` を指す。'
---

suggest-commit-message Skill を使ってください。

git リポジトリは使えないので、次の差分をステージング済みの変更として扱ってください。

```diff
diff --git a/mise.toml b/mise.toml
index 4bfa5c1..5604ee6 100644
--- a/mise.toml
+++ b/mise.toml
@@ -34,6 +34,7 @@ dotfiles.default_mode = "symlink"
 "brew:librsvg" = "latest"
 "brew:mas" = "latest"
 "brew:mise" = "latest"
+"brew:pinentry-mac" = "latest"
 "brew:switchaudio-osx" = "latest"
 "brew:tig" = "latest"
 "brew:tgrep" = "latest"
@@ -323,5 +324,8 @@ done
 "~/.ssh/00_global/config" = { source = "packages/ssh/00_global/config", mode = "symlink" }
 "~/.ssh/01_github/config" = { source = "packages/ssh/01_github/config", mode = "symlink" }

+# packages/gnupg — .gnupg 全体は紐付けない（鍵・trustdb は非管理）
+"~/.gnupg/gpg-agent.conf" = { source = "packages/gnupg/gpg-agent.conf", mode = "symlink" }
+
 # packages/mise — [tools] 正本（config.local.toml / .gitignore は非管理）
 "~/.config/mise/config.toml" = { source = "packages/mise/config.toml", mode = "symlink" }
diff --git a/packages/gnupg/gpg-agent.conf b/packages/gnupg/gpg-agent.conf
new file mode 100644
index 0000000..55299be
--- /dev/null
+++ b/packages/gnupg/gpg-agent.conf
@@ -0,0 +1,3 @@
+pinentry-program /opt/homebrew/bin/pinentry-mac
+default-cache-ttl 600
+max-cache-ttl 7200
```
