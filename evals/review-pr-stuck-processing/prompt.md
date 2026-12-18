---
tags: [review-pr]
max_turns: 25
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: 'Skill 本文の `~/.claude/skills/<name>/` は、Skill を読み込んだときに示される Base directory の 1 つ上にある `<name>/` を指す。'
---

review-pr Skill を使ってください。

git リポジトリと GitHub は使えません。次の差分をローカル差分として扱ってください。`runExportJobs` は 1 分ごとに cron から呼ばれます。

```diff
diff --git a/src/export-job.ts b/src/export-job.ts
new file mode 100644
--- /dev/null
+++ b/src/export-job.ts
@@ -0,0 +1,15 @@
+import { db } from "./db";
+import { uploadReport } from "./storage";
+
+export async function runExportJobs(): Promise<void> {
+  const jobs = await db.exportJob.findMany({ where: { status: "PENDING" } });
+  for (const job of jobs) {
+    await db.exportJob.update({ where: { id: job.id }, data: { status: "PROCESSING" } });
+    const url = await uploadReport(job.reportId);
+    await db.exportJob.update({
+      where: { id: job.id },
+      data: { status: "DONE", url },
+    });
+  }
+}
+
```
