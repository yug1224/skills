---
name: review-pr
description: GitHub PR かローカル差分をレビューし、判定と P0〜P3 の指摘（そのまま貼れるインラインコメント案）を固定テンプレートで返す。PR のレビューレポートや、PR 作成前のセルフレビューがほしいときに使う。コメント投稿・コード修正はしない。形式を問わないバグ探しや PR へのコメント投稿は組み込みの /code-review を使う
license: MIT
---

差分を既存実装と対象リポジトリのルールに照らしてレビューし、`review-report-rule` の出力テンプレートで報告する。

**Input**: GitHub PR URL・PR 番号・`ローカル差分` のいずれか（任意）。無ければ現在のブランチの PR を `gh pr view` で探し、それも無ければローカル差分を対象にする。差分も空なら入力を求めて終了する。

## Steps

1. `~/.claude/skills/shared-rules/references/conventions/code-review-rule.md` と `review-report-rule.md` を Read する。`~/.claude/skills/local-rules/references/conventions/code-review-rule.local.md` が存在すれば Read する（矛盾時は `.local.md` を優先）。`~/.claude/skills/` が無い環境（クラウドのエージェントなど）では、`~/.claude/skills/` をこの SKILL.md のある Skill フォルダの親（`shared-rules/`・`local-rules/` が並ぶ場所）に読み替える。この読み替えは、以降の手順と、読んだ規約の中に書かれた `~/.claude/skills/` のパスにも当てる。そこにも `shared-rules/` が無ければ、同じ相対パスを `https://raw.githubusercontent.com/yug1224/skills/main/skills/shared-rules/` から取って読む（後の手順で実行するスクリプトも同じく一時ファイルに取る）。どれも読めなければ、リポジトリや他のレビュー Skill の型で代わりに出さず、読めなかったことを伝えて止める
2. 対象を取る
   - PR: 読み取りの `gh`（`gh pr view` / `gh pr diff` / `gh pr checks`）で、タイトル・本文・ベースブランチ・差分・CI 状態・既存レビューコメントを取る。`gh` が使えなければ GitHub MCP で代替する
   - ローカル差分: `code-review-rule` の「対象と比較先」に従う
3. `code-review-rule` の「対象と比較先」で読むものを読み、「重要度」「指摘の絞り方」「見落としやすい観点」に従って指摘の下書きを出す
4. 次の条件に当てはまる pstack の Skill も、`~/.claude/skills/shared-rules/references/conventions/pstack-rule.md` に従って走らせ（両方当たれば両方）、裏付けのある指摘を下書きに加える（重要度は `code-review-rule` で付け直す）
   - 差分がデータやファイルの書き込み・削除・認証・認可・金額・並行処理・リトライ・非同期ジョブ・状態遷移に触れるとき、または入力に「敵対的」とあるとき: `interrogate`
   - 共通基盤・DB スキーマ・外部 I/F など差分の外への波及が大きい変更、または入力に「影響範囲」とあるとき: `blast-radius`（確認できた壊れる経路を下書きに加え、未証明の安全前提は確認手段を添えて「反証できなかった点」に回す。検証用スクリプトは `code-review-rule` の「一時ファイル」に従う）
5. `review-report-rule` の「反証」を通す。`code-review-rule` の「ローカル検証」の lefthook は回さない（oxlint の `--fix` で作業ツリーが変わるため）。実行して確かめるのは、反証の再現テストとコマンドだけにする
6. `review-report-rule` の「出す前の検査」を通してから、出力テンプレートで提示する。判定のラベルは ✅ Approve / ⚠️ Comment / ❌ Request Changes。「対象 / スコープ」には PR かローカル差分か、比較先、変更ファイル数、CI 状態（PR のとき）と、手順 4 の結果を `pstack: interrogate 実施` / `pstack: blast-radius 実施` / `pstack: 対象外（<当てはまらなかった理由>）` / `pstack: なし（<探した場所と、そこに無かったもの>）` のどれかの 1 行で書く。条件に当たるのに走らせなかったときは、走らせてから出す
7. ユーザーの依頼に `/apply-review-feedback` もあれば、報告のあとに `~/.claude/skills/apply-review-feedback/SKILL.md` を Read して、同じ対象で続ける（`disable-model-invocation` のため Skill ツールでは呼べない）
