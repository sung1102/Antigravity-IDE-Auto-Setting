---
description: 手動觸發之 UI 評估與設計分流參考規範（已停用常駐自動注入；僅於明確美化介面或呼叫 auto-ui-architect 時使用）。
trigger: manual
---

# UI 評估與分流規範（Manual UI Router）

僅當使用者明確要求「美化介面、翻新排版、設計系統對齊」或直接呼叫 `/auto-ui-architect` 時套用：

1. **僅微調 1–2 個局部樣式**：直接對齊專案既有的 `DESIGN.md` / Styles / Tokens 完修，不輸出長篇評分報告。
2. **整頁美化、新增完整畫面或新專案 UI**：載入 `auto-ui-architect` 執行對應模式（模式 A / B / C）。
3. **防誤觸與邏輯凍結**：純後端、韌體、CLI、邏輯除錯或一般 XAML 資料綁定問題**不得**套用本規範，亦不得改動既有事件與 API 綁定。
