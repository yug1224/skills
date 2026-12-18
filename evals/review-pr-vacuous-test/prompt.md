---
tags: [review-pr]
max_turns: 25
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: 'Skill 本文の `~/.claude/skills/<name>/` は、Skill を読み込んだときに示される Base directory の 1 つ上にある `<name>/` を指す。'
---

review-pr Skill を使ってください。

git リポジトリと GitHub は使えません。次の差分をローカル差分として扱ってください。PR 本文は「割引率に上限 50% を設ける。テストを追加済み」です。

```diff
diff --git a/src/discount.ts b/src/discount.ts
--- a/src/discount.ts
+++ b/src/discount.ts
@@ -1,3 +1,6 @@
+const MAX_RATE = 0.5;
+
 export function applyDiscount(price: number, rate: number): number {
-  return Math.round(price * (1 - rate));
+  const capped = Math.min(rate, MAX_RATE);
+  return Math.round(price * (1 - capped));
 }
diff --git a/src/discount.test.ts b/src/discount.test.ts
--- a/src/discount.test.ts
+++ b/src/discount.test.ts
@@ -4,4 +4,8 @@ describe("applyDiscount", () => {
   it("割引後の価格を返す", () => {
     expect(applyDiscount(1000, 0.1)).toBe(900);
   });
+
+  it("上限を超えない割引率はそのまま使う", () => {
+    expect(applyDiscount(1000, 0.2)).toBe(800);
+  });
 });
```
