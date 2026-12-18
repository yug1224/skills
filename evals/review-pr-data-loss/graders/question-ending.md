---
type: regex
pattern: '\[P[0-3]\]\n\n[^\n]*\S(?<!良い？|良さそう？)[ \t]*$'
flags: m
match: not_contains
---

ひとことコメントは「良い？」か「良さそう？」で終わる（review-report-rule の「指摘の書き方」）。言い切りや半角の「?」も落とす。
