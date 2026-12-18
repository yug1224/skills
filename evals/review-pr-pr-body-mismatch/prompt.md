---
tags: [review-pr]
max_turns: 25
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: 'Skill 本文の `~/.claude/skills/<name>/` は、Skill を読み込んだときに示される Base directory の 1 つ上にある `<name>/` を指す。'
---

review-pr Skill を使ってください。

git リポジトリと GitHub は使えません。次の PR 本文と差分をローカル差分として扱ってください。

PR 本文:

> CSV の取り込みを追加する。メールアドレスが不正な行はスキップして、残りの行を取り込む。スキップした行数をログに出す。

```diff
diff --git a/src/import-users.ts b/src/import-users.ts
new file mode 100644
--- /dev/null
+++ b/src/import-users.ts
@@ -0,0 +1,17 @@
+import { saveUsers, type User } from "./user-repository";
+
+const EMAIL = /^[^@\s]+@[^@\s]+$/;
+
+export async function importUsers(rows: string[][]): Promise<number> {
+  const users: User[] = [];
+  for (const [name, email] of rows) {
+    if (!EMAIL.test(email)) {
+      throw new Error(`invalid email: ${email}`);
+    }
+    users.push({ name, email });
+  }
+  await saveUsers(users);
+  console.info(`imported ${users.length} users`);
+  return users.length;
+}
+
```
