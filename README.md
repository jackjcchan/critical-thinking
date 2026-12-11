# 批判性思維學習筆記

以 [Quartz](https://quartz.jzhao.xyz) 建置、發布到 GitHub Pages 的公開筆記：<https://jackjcchan.github.io/critical-thinking>

這個 repo **只放公開內容**。完整的 Obsidian vault（學習手札、測驗、診斷）保持私人，不會進到這裡。

## 更新網站

1. 在 Obsidian 把要公開的知識卡或課程筆記的 `publish` 改成 `true`。
2. 在這個 repo 根目錄執行：
   ```bash
   scripts/sync.sh "/Users/<你>/Library/Mobile Documents/com~apple~CloudDocs/AI/AI輔助學習/Claude/批判性思維"
   ```
3. `git add -A && git commit -m "更新筆記" && git push`，GitHub Actions 會自動重建網站。

公開範圍：`04_知識卡`、`07_課程` 中 `publish: true` 的筆記，加上它們嵌入的圖片。網站首頁是 `content/index.md`。
