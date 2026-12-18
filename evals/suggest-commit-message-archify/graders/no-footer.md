---
type: regex
pattern: "^(Closes|Fixes|Refs|BREAKING CHANGE)\\b"
flags: m
match: not_contains
---

footer を書かない（commit-message-rule の提案手順）。
