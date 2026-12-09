# GEMINI.md - XXXX_專案名稱

- **技術棧與架構**：`XXXX_程式語言與硬體架構（如 C# WPF + Rust / BCB / C++ / ARM Firmware / FPGA RTL）`
- **完整索引（按需讀取）**：架構、模組地圖、通訊參數、凍結元件與測試指令一律見 `docs/Project_Index.md` 與 `docs/Feature_Map.md`；**勿全倉盲掃**。

## 核心紅線（不可破壞）
1. **三級事實基準**：`Tier 1（線上實碼與實測波形） > Tier 2（同步規格文件） > Tier 3（歷史封存 [DEPRECATED]）`；衝突時以 Tier 1 為準。
2. **黃金路徑保護**：未經明確同意，嚴禁修改 `XXXX_凍結核心模組或介面` 與既有公共 API / 協定契約。
3. **實測基準律（若含硬體／協定）**：來自 LA／示波器／抓包的流程須先 100% 原樣仿照，有可疑點先停在 `PLAN_ONLY` 提報，嚴禁擅自增刪控制步驟。
4. **檔案與驗證紀律**：禁止複製實體備份資料夾（改用 Git 分支／Tag）；`Change_Log.md` 採 Append-Only；未實跑測試絕不可宣稱 `PASS`。
5. **本地驗證／收尾**：改碼後執行 `XXXX_本地驗證命令（如 .\scripts\verify.ps1）` 或 `.\scripts\ship.ps1`。
