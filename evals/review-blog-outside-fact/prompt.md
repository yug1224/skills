---
tags: [review-blog]
max_turns: 30
allowed_tools: [Read, Glob, Grep, Skill, WebFetch]
append_system_prompt: 'Skill 本文の `~/.claude/skills/<name>/` は、Skill を読み込んだときに示される Base directory の 1 つ上にある `<name>/` を指す。'
---

review-blog Skill を使って、次の Zenn の下書きをレビューしてください。記事は下に全文を貼ります。

````markdown
---
title: 'mise bootstrap で新しい Mac の環境を 1 コマンドで作る'
---

## はじめに

こんにちは！ぷーじです。

新しい Mac を買ったときに、開発環境を手で作り直すのが面倒でした。そこで mise の `bootstrap` に寄せて、`mise bootstrap --yes` 1 回で戻るようにしました。この記事では、その構成と、ハマったところを書きます。

## 全体像

`mise.toml` に、入れるパッケージ・clone するリポジトリ・ツールの版を宣言しています。

```toml:mise.toml
[bootstrap.packages]
"brew:git" = "latest"

[bootstrap.repos]
"~/Workspaces/yug1224/skills" = { url = "https://github.com/yug1224/skills" }

[tools]
node = "24"
pnpm = "latest"

[tasks.bootstrap]
run = "echo 'node と pnpm を使う処理はここに書けない'"
```

https://mise.jdx.dev/bootstrap.html

## ハマったところ

`[tasks.bootstrap]` は、`mise bootstrap` の最初、`[tools]` のツールを入れる前に実行されます。そのため、ここでは node や pnpm を使う処理を書けません。pnpm の依存を入れる処理は、`mise bootstrap` のあとに手で `pnpm install` を実行しています。

## おわりに

`mise bootstrap` に寄せてから、新しい Mac でも 30 分ほどで元の環境に戻るようになりました。よければ試してみてください！
````
