#!/bin/bash
# 從 Obsidian vault 同步「要公開」的筆記到網站 repo 的 content/。
# 只複製 04_知識卡、07_課程 中 frontmatter 含 publish: true 的 .md，
# 以及這些筆記嵌入的 _assets 圖片。其他資料夾（手札、測驗、診斷…）一律不碰。
#
# 用法：在 repo 根目錄執行
#   scripts/sync.sh "/path/to/批判性思維"
set -euo pipefail

VAULT="${1:-${VAULT:-}}"
if [ -z "$VAULT" ] || [ ! -d "$VAULT" ]; then
  echo "用法：scripts/sync.sh <vault 路徑>" >&2; exit 1
fi
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CONTENT="$REPO/content"

# 來源資料夾 → 網站上的資料夾名稱
PAIRS="04_知識卡:知識卡 07_課程:課程"

is_published() {
  # 只看 frontmatter（第一個 --- 到第二個 ---）
  awk 'NR==1 && $0!="---"{exit 1} NR>1 && $0=="---"{exit} NR>1 && $0 ~ /^publish:[ \t]*true[ \t]*$/ {found=1} END{exit !found}' "$1"
}

count=0
for pair in $PAIRS; do
  src="${pair%%:*}"; dst="${pair##*:}"
  rm -rf "$CONTENT/$dst"
  [ -d "$VAULT/$src" ] || continue
  while IFS= read -r -d '' f; do
    if is_published "$f"; then
      rel="${f#$VAULT/$src/}"
      mkdir -p "$CONTENT/$dst/$(dirname "$rel")"
      cp "$f" "$CONTENT/$dst/$rel"
      echo "  + $dst/$rel"
      count=$((count+1))
    fi
  done < <(find "$VAULT/$src" -type f -name '*.md' -print0)
done

# 複製已公開筆記嵌入的 _assets 圖片
rm -rf "$CONTENT/_assets"
if [ -d "$VAULT/_assets" ] && [ "$count" -gt 0 ]; then
  grep -rhoE '!\[\[[^]|#]+' "$CONTENT" --include='*.md' 2>/dev/null | sed 's/^!\[\[//' | sort -u | while IFS= read -r name; do
    base="$(basename "$name")"
    hit="$(find "$VAULT/_assets" -type f -name "$base" | head -1)"
    if [ -n "$hit" ]; then
      mkdir -p "$CONTENT/_assets"; cp "$hit" "$CONTENT/_assets/"; echo "  + _assets/$base"
    fi
  done
fi

echo "已同步 $count 篇公開筆記。檢查 git diff 後 commit 並 push，網站會自動更新。"
