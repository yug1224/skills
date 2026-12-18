---
tags: [suggest-branch-name]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: 'Skill 本文の `~/.claude/skills/<name>/` は、Skill を読み込んだときに示される Base directory の 1 つ上にある `<name>/` を指す。'
---

suggest-branch-name Skill を使ってください。チケットは PROJ-1234 です。

チケット PROJ-1234 の内容: ログイン画面で、パスワードの表示切替ボタンを押しても入力欄が平文にならない不具合を直す。
