#!/usr/bin/env bash
# CONVENTIONS.md のうち機械で見られる決まりを検査する。
# - Skill 名の動詞が許可リストにある
# - description に「ときに使う」がある（参照専用の *-rules は除く）
# - skills/ の中の ~/.claude/skills/<skill>/<path> が、渡したリポジトリのどれかに実在する
# 使い方: scripts/check-skills.sh [repo...]（既定はこのリポジトリ。private 側から呼ぶときは公開側も渡す）
set -euo pipefail

verbs='suggest|review|plan|analyze|apply|create'
# shortcut: 動詞の決まりより前に付けた名前。次に触るときに改名して、ここから消す。private 側の名前は CHECK_SKILLS_LEGACY で渡す
legacy='write-graphic-prompt'${CHECK_SKILLS_LEGACY:+|$CHECK_SKILLS_LEGACY}
# dotfiles の skills:update が別に入れる外部 Skill
external='archify|grilling|yomiyasu'

if [[ $# -eq 0 ]]; then set -- "$(cd "$(dirname "$0")/.." && pwd)"; fi

fail=0
err() { echo "check-skills: $*" >&2; fail=1; }

find_skill() {
  local repo
  for repo in "${roots[@]}"; do
    if [[ -d "$repo/skills/$1" ]]; then echo "$repo/skills/$1"; return; fi
  done
}

roots=("$@")
for repo in "${roots[@]}"; do
  for md in "$repo"/skills/*/SKILL.md; do
    name="$(basename "$(dirname "$md")")"
    [[ "$name" == *-rules ]] && continue
    if ! [[ "$name" =~ ^(local-)?($verbs)- || "$name" =~ ^($legacy)$ ]]; then
      err "$md: 動詞が $verbs のどれでもない"
    fi
    desc="$(awk 'NR==1 && /^---$/ {f=1; next} f && /^---$/ {exit} f && /^description:/' "$md")"
    [[ "$desc" == *ときに使う* ]] || err "$md: description に「ときに使う」がない"
  done

  # 参照は ~/ のまま文字列で探すので展開しない
  # shellcheck disable=SC2088
  while IFS=: read -r file ref; do
    rest="${ref#\~/.claude/skills/}"
    skill="${rest%%/*}"
    path="${rest#"$skill"}"
    [[ "$skill" =~ ^($external)$ ]] && continue
    dir="$(find_skill "$skill")"
    if [[ -z "$dir" ]]; then
      # local-rules は private 側にしかなく、公開側は「あれば Read」で参照する
      [[ "$skill" == local-rules ]] && continue
      err "$file: $ref の Skill がない"
    # overlays/<skill>.md は使うときに作るので、無くてよい
    elif [[ -n "$path" && "$path" != /references/overlays/* && ! -e "$dir$path" ]]; then
      err "$file: $ref がない"
    fi
  done < <(grep -rnoE '~/\.claude/skills/[A-Za-z0-9_./-]*[A-Za-z0-9_/-]' "$repo/skills" | sed -E 's/^([^:]*):[0-9]+:/\1:/')
done

exit "$fail"
