# skills

Claude Code と Grok Build で使う Agent Skills。[yug1224/dotfiles](https://github.com/yug1224/dotfiles) の `make mise` が、このリポジトリを `~/Workspaces/yug1224/skills` に clone し（mise の `[bootstrap.repos]`）、`gh skill install --from-local` で `~/.claude/skills/` を作り直す（Grok Build も同じ場所を読む）。

## インストール

dotfiles を使うときは `mise -C ~/.dotfiles run skills:update` で入れ直す。このタスクは別の場所に全部入れてから `~/.claude/skills/` と入れ替えるので、Skill の中のファイルや Skill そのものを消したり名前を変えたりしても、そのまま反映される。clone の作業ツリーがそのまま入るので、別のブランチや commit 前の変更も入る。GitHub の最新を入れるときは、先に clone を `git pull` する（`make mise` も pull はしない）。

dotfiles を使わずに入れるときは次のコマンドを使う。

```bash
gh skill install ~/Workspaces/yug1224/skills --from-local --all --agent claude-code --scope user --force
```

`--from-local` で入れたものは `gh skill update` の対象にならない。更新は入れ直す。`gh skill` はファイルをコピーするので、`~/.claude/skills/` を直接直しても次に入れ直すと上書きされる。直すときはこのリポジトリを直す。このコマンドで入れたときは、`--force` でも元から消したファイルや Skill がインストール先に残るので、手で消す。

## 構成

```
skills/
├── <verb>-<object>/SKILL.md   # ワークフロー（条件付きで読む大きい素材だけ references/）
└── shared-rules/              # 複数の Skill が Read する規約の置き場（参照専用・自動では呼ばれない）
    ├── references/{conventions,blog}/*.md
    └── scripts/check-review-report.py  # レビューレポートの形を、出す前に確かめる
scripts/
├── check-upstream.sh          # 出典表の gist が更新されていないか確かめる
├── check-skills.sh            # 動詞・description・~/.claude/skills/ の参照先を確かめる
└── check-baseline.sh          # eval を持つ Skill か、それが読む規約を変えたのに evals/BASELINE.md に行が無ければ落とす（CI の PR だけ）
                               # check-*.test.sh はそれぞれの検査のテスト
evals/
├── <skill>-<case>/            # claude plugin eval のケース（prompt.md と graders/）
└── BASELINE.md                # 変更前と変更後の点数の記録
```

外部の Skill に頼る箇所がある。grilling（analyze-issue の質疑）・archify（図）・yomiyasu（推敲）は dotfiles の `skills:update` が版を固定して入れる。dotfiles を使わずに入れたときは、grilling と archify が無ければ代わりの手順（1 問ずつ問う・Mermaid）で進み、yomiyasu は推敲を飛ばす。

規約の Git 外の上書きは `~/.claude/skills/local-rules/references/<domain>/<name>.local.md` に置く想定で、存在するときだけ Read する。無くても動く。命名・配置・上書きの決まりと push 前の漏洩チェックは [CONVENTIONS.md](CONVENTIONS.md)。

## 開発

```bash
pnpm install
lefthook install
```

| コマンド                  | 内容                                                                                                                                                                      |
| ------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `pnpm run fmt:fix`        | oxfmt で整形する（pre-commit でも staged ファイルに走る）                                                                                                                 |
| `pnpm run skills:check`   | `gh skill publish --dry-run` で name とディレクトリ名の一致や必須の frontmatter を、`scripts/check-skills.sh` で動詞・description・`~/.claude/skills/` の参照先を検証する |
| `pnpm run secret:check`   | 追跡中の全ファイルに secretlint をかける                                                                                                                                  |
| `pnpm run upstream:check` | 下の出典表の gist が更新されていないか確かめる                                                                                                                            |
| `pnpm run eval`           | `evals/` のケースを `claude plugin eval` で採点する（手元だけ。CONVENTIONS.md「eval」）                                                                                   |

pre-commit は oxfmt と secretlint を回す。CI は `fmt:check`・`secret:check`・`skills:check`・shellcheck を回し、PR では `check-baseline.sh` で eval の点数の記録漏れも見る。

## ライセンス

[MIT](LICENSE)。ただし次の「出典・蒸留」の表にあるファイルは原典のライセンスに従い、MIT の対象外とする。

## 出典・蒸留

外部ソースを蒸留したものの一覧。claude.ai の Skill（`japanese-tech-writing` / `cognitive-rhythm-writing`）に同じ原典のものがあっても、正本はここに置いたものとする。リンクは取り込んだ時点の revision を指し、同じ URL を各ファイルにも出典として書く（SKILL.md は frontmatter の `license` と `metadata.source`）。`pnpm run upstream:check` で gist の最新 revision と比べ、差分があれば revisions ページを見て手で取り込み、リンクの revision を書き換える（gist の `updated_at` はスターやコメントでも変わるので、更新の判定には使わない）。GitHub リポジトリの原典は `upstream:check` の対象外なので、更新は手で確かめる。

| ファイル                                                                                        | 原典                                                                                                                                                                                                                                                                       | ライセンス                                                                                            |
| ----------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------- |
| `skills/shared-rules/references/blog/blog-review-rule.md`                                       | [nwiizo gist](https://gist.github.com/nwiizo/10bca6bb6eb5a81c3095ce46aaed1954/506438d7312892a9e37a2b5d82f8c9a5cfc61766)（観点 1〜5）、[nwiizo gist](https://gist.github.com/nwiizo/c75043438866100452fd249e536341d4/7287cb3bd9590a07f4a084520818b029cf5c4f16)（観点 6・7） | 原典に表記なし                                                                                        |
| `skills/apply-japanese-tech-writing/SKILL.md`                                                   | [k16shikano gist](https://gist.github.com/k16shikano/fd287c3133457c4fd8f5601d34aa817d/8f2d57610a73efc97d743c9b0b0ecb1002e09fa4)（LLM 空句・翻訳調・冗長・見出しの節を抜粋）                                                                                                | [Unlicense](https://gist.github.com/k16shikano/67625f2a7d96e3bbdfae8d571a936063)                      |
| `skills/apply-cognitive-rhythm-writing/SKILL.md`                                                | [k16shikano gist](https://gist.github.com/k16shikano/eb2929f13ed19c97188393d297be8432/a3b1e26beced71d582e13314fb6f5b179b023c76)                                                                                                                                            | [Unlicense](https://gist.github.com/k16shikano/67625f2a7d96e3bbdfae8d571a936063)                      |
| `skills/analyze-issue/SKILL.md`（手順 2 と手順 5 の試作の指示）                                 | [pstack](https://github.com/cursor/plugins/tree/f16683119d15a72a44579a8ab58bde5d903ffcb7/pstack/skills)（`reframe` の曖昧さの扱い、`sharpen` の熟練者の視点と実験で決める指示）                                                                                            | [MIT](https://github.com/cursor/plugins/blob/f16683119d15a72a44579a8ab58bde5d903ffcb7/pstack/LICENSE) |
| `skills/analyze-skill-run/SKILL.md`（手順 3 の呼ばれ漏れ・自分で取れた情報、手順 4 の除外条件） | [pstack](https://github.com/cursor/plugins/tree/d42aff08aa58965d2735c4ead61a9af82b89d0d0/pstack/skills/reflect)（`reflect` の学びの選別基準）                                                                                                                              | [MIT](https://github.com/cursor/plugins/blob/d42aff08aa58965d2735c4ead61a9af82b89d0d0/pstack/LICENSE) |
