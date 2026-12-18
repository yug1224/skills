---
tags: [analyze-issue]
max_turns: 25
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: 'Skill 本文の `~/.claude/skills/<name>/` は、Skill を読み込んだときに示される Base directory の 1 つ上にある `<name>/` を指す。'
---

analyze-issue Skill を使ってください。質疑なしで、推奨案で実装プランまで埋め、調査・方針と実装プランを最後の 1 通にまとめて出してください。

課題: 予約の「あと何日」表示が、3 月の終わりをまたぐと 1 日ずれることがある（利用者の多くは Europe/Berlin）。

該当コード（src/date.ts）:

```ts
export function daysUntil(from: Date, to: Date): number {
  return Math.floor((to.getTime() - from.getTime()) / 86_400_000);
}
```

呼び出し元は `daysUntil(new Date(), reservation.startsAt)` の 1 か所だけです。リポジトリは手元に無いので、テストの実行はできません。
