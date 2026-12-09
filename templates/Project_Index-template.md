# Project_Index.md - XXXX_專案名稱 專案記憶與架構導覽地圖

> 本文件為 **雙層記憶架構（Layer 2）**：完整模組索引、跨層契約與驗證入口集中於此按需讀取；根目錄 `GEMINI.md` 維持 `<= 1200` 字元極簡紅線，避免每輪對話消耗過多常駐配額。

---

## 一、 專案基本資料與技術棧組合
- **專案名稱**：`XXXX_專案名稱`
- **技術棧組合**：`XXXX_單一或混合架構（如 C# WPF + Rust cdylib / C++ / BCB / ARM Firmware / Verilog RTL）`
- **Hygiene Profile(s)**：`XXXX_CSharp|BCB|CPP|Rust|Firmware|RTL（可多選逗號分隔）`
- **GitHub / 遠端倉庫**：`XXXX_倉庫網址`

---

## 二、 核心模組導覽地圖 (依技術棧選填，無則填無)

| 層級 / 模組 | 目錄 / 關鍵檔案 | 職責與邊界 | 凍結 / 黃金路徑狀態 |
|---|---|---|---|
| Host UI / 應用層（C# / BCB / Web） | `XXXX_路徑` | `XXXX_職責` | `XXXX_凍結或可改` |
| 高效能核心 / FFI（Rust / C / C++） | `XXXX_路徑（含 #[repr(C)] ABI 邊界）` | `XXXX_職責` | `XXXX_凍結或可改` |
| 韌體 / 驅動層（ARM / MCU / HAL） | `XXXX_路徑` | `XXXX_職責` | `XXXX_凍結或可改` |
| 硬體 / FPGA（Verilog / SV / XDC） | `XXXX_路徑` | `XXXX_職責` | `XXXX_凍結或可改` |
| 驗證與本地腳本 | `scripts/verify.ps1`, `scripts/ship.ps1`, `docs/Feature_Map.md` | 一鍵自檢、防耗能門檻與本地推送 | 必過門檻 |

---

## 三、 跨層契約、硬體時序與 FFI 邊界摘要
- **通訊協定／介面**：`XXXX_USB / FT601Q / eDP AUX / I2C / SPI / UART / Register Map 關鍵參數`
- **多語言 FFI / ABI 邊界（如 C# + Rust）**：`XXXX_結構對齊、字串編碼與記憶體釋放責任`
- **實測基準檔案**：`XXXX_波形／抓包或專案專屬 .agents/skills/ 路徑`

---

## 四、 驗證入口與檔案同步清單
- **跨機自包含驗證**：`powershell.exe -ExecutionPolicy Bypass -File .\scripts\verify.ps1`
- **本地一鍵驗證＋提交＋推送**：`powershell.exe -ExecutionPolicy Bypass -File .\scripts\ship.ps1 -CommitMessage "chore: ..." -Push`
- **本機全域體檢（有裝 `~/.gemini/config` 時）**：`powershell.exe -ExecutionPolicy Bypass -File "$HOME\.gemini\config\scripts\apply-project-hygiene.ps1" -ProjectRoot . -Profiles XXXX_Profiles -AuditOnly`
- **已封存／過時文件 (`[DEPRECATED / HISTORICAL]`)**：`XXXX_舊文件路徑（嚴禁作為實作依據）`
