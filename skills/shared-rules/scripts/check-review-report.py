#!/usr/bin/env python3
"""review-report-rule の「指摘の書き方」と「出力テンプレート」のうち、形（判定・節の順番・ひとことの語尾・残件の数・場所）を確かめる。字数は目安なので見ない。

使い方: check-review-report.py <レポートのファイル> [--root <リポジトリ>]
  --root を渡すと、「場所:」の `path:行` がそのリポジトリのファイルに実在するかも確かめる（コードのレビューのとき）。
落ちた項目を 1 行ずつ出して終了コード 1 を返す。全部通れば終了コード 0。
"""

import pathlib
import re
import sys

UNRESOLVED_MAX = 3
ENDINGS = ("良い？", "良さそう？")


def check(text, root=None):
    errors = []
    lines = text.splitlines()

    if not re.search(r"^### 判定: (✅|⚠️|⚠|❌)", text, re.M):
        errors.append("「### 判定: ✅ / ⚠️ / ❌」の見出しが無い")
    order = ["### 判定:", "### 対象 / スコープ", "### 反証できなかった点"]
    pos = [text.find(h) for h in order]
    for h, p in zip(order, pos):
        if p < 0:
            errors.append(f"「{h}」の節が無い")
    if all(p >= 0 for p in pos) and pos != sorted(pos):
        errors.append("節の順番が「判定 → 対象 / スコープ → … → 反証できなかった点」になっていない")

    for i, line in enumerate(lines):
        if not re.fullmatch(r"\s*\[P[0-3]\]\s*", line):
            continue
        hitokoto = next((l.strip() for l in lines[i + 1 : i + 3] if l.strip()), "")
        if not hitokoto.endswith(ENDINGS):
            errors.append(f"{i + 1} 行目のひとことが「良い？」か「良さそう？」で終わっていない: {hitokoto}")


    if pos[2] >= 0:
        section = re.split(r"^#{1,3} ", text[pos[2] :].split("\n", 1)[-1], flags=re.M)[0]
        items = [l for l in section.splitlines() if re.match(r"[-*] ", l)]
        if len(items) > UNRESOLVED_MAX:
            errors.append(f"「反証できなかった点」が {len(items)} 件（{UNRESOLVED_MAX} 件まで）")

    if root is not None:
        for i, line in enumerate(lines):
            if not line.startswith("場所:"):
                continue
            for path, start, end in re.findall(r"`([^`\s:]+):(\d+)(?:-(\d+))?`", line):
                start, end = int(start), int(end or start)
                f = root / path
                if not f.is_file():
                    errors.append(f"{i + 1} 行目の場所 {path} がリポジトリに無い")
                    continue
                n = len(f.read_text(errors="replace").splitlines())
                if not 1 <= start <= end <= n:
                    errors.append(f"{i + 1} 行目の場所 {path}:{start}-{end} がファイルの行数（{n} 行）の外にある")
    return errors


def main(argv):
    if not argv or argv[0] in ("-h", "--help"):
        print(__doc__.strip())
        return 2
    root = None
    if "--root" in argv:
        k = argv.index("--root")
        root = pathlib.Path(argv[k + 1])
        argv = argv[:k] + argv[k + 2 :]
    errors = check(pathlib.Path(argv[0]).read_text(), root)
    for e in errors:
        print(f"NG: {e}")
    if not errors:
        print("OK")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
