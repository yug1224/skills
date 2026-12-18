---
name: shared-rules
description: 他の Skill とカーネルが Read する公開規約の置き場。直接は使わない
license: MIT
disable-model-invocation: true
---

規約は相互に参照するので、ディレクトリ構成を保ったまま `references/` にまとめる。Read するパスは `~/.claude/skills/shared-rules/references/<domain>/<name>.md`。

| ファイル                                         | 内容                                       |
| ------------------------------------------------ | ------------------------------------------ |
| `references/conventions/branch-name-rule.md`     | ブランチ名                                 |
| `references/conventions/commit-message-rule.md`  | コミットメッセージ                         |
| `references/conventions/code-review-rule.md`     | レビューの重要度・比較先・一時ファイル     |
| `references/conventions/review-report-rule.md`   | レビューの反証と出力の型                   |
| `references/conventions/review-feedback-rule.md` | 指摘対応                                   |
| `references/conventions/diagram-rule.md`         | PR・ADR・開発ログの図（archify）           |
| `references/conventions/pstack-rule.md`          | pstack の Skill の呼び方                   |
| `references/blog/blog-review-rule.md`            | ブログ記事の評価基準                       |
| `references/blog/blog-writing-style-rule.md`     | ブログの文体・構成（JTW の blog Override） |
| `references/blog/cognitive-rhythm-rule.md`       | 説明文の緩急（体験記・読み物だけ）         |

各規約の Git 外の上書きは `~/.claude/skills/local-rules/references/<domain>/<name>.local.md` に置く（存在するときだけ Read し、矛盾時はそちらを優先）。

## パスの読み替え

`~/.claude/skills/` が無い環境（クラウドのエージェントなど）で、この節を指した Skill が従う。

- `~/.claude/skills/` を、その Skill のフォルダの親（`shared-rules/`・`local-rules/` が並ぶ場所）に読み替える。読み替えは、以降の手順と、読んだ規約の中に書かれた `~/.claude/skills/` のパスにも当てる
- そこにも `shared-rules/` が無ければ、同じ相対パスを `https://raw.githubusercontent.com/yug1224/skills/main/skills/shared-rules/` から取って読む。後の手順で実行するスクリプトも同じく一時ファイルに取る
- どれも読めなければ、リポジトリや他のレビュー Skill の型で代わりに出さず、読めなかったことを伝えて止める
