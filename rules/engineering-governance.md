---
description: 全域工程治理雙模式閘道（預設 Lite 快車道，僅在顯式要求時啟用 Strict 完整審核）。
trigger: always_on
---

# Global Engineering Governance (Lite / Strict)

## 1. 預設 Lite 模式（日常開發快車道）
- **最小改動**：僅讀取與修改問題直接相關的檔案，**禁止主動載入任何大型 `SKILL.md` 或掃描全倉文件**。
- **不代跑收尾流程**：**嚴禁**主動執行 `git branch`、`git commit`、`git push`、更新 `Change_Log.md` 或跑長時間驗證腳本；改於結尾提供 1 行本機指令供使用者自行執行。
- **精簡回覆**：直接說明根因、修改內容與建議測試指令，**不輸出 7 大冗長區塊**。
- **不可妥協底線**：原因不明時先唯讀查證不猜改；禁止複製實體備份資料夾；未實跑測試絕不可宣稱 `PASS`，需區分已確認事實與推論；不破壞既有公共 API 與黃金路徑。

## 2. Strict 模式（必須顯式觸發）
- **唯一觸發條件**：使用者明確輸入 `[STRICT]`、`/skill`（如 `/engineering-review-orchestrator`），或白話明確要求「嚴格審核／深度審查／完整流程」。
- **禁止自動升級**：不得僅因涉及協定、跨層或 RTL 就自行升級 Strict；若 Lite 下研判風險過高，僅用 1 行詢問是否切換 `[STRICT]`，未獲確認前不得展開多技能流程。
