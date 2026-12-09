# 專案導入與 AI 協同開發通用提示詞手冊 (Project Onboarding Prompts)

本手冊提供三大開發情境的標準填空範本。使用者只需複製對應情境區塊，將所有 `XXXX` 替換為實際專案資訊，直接貼入 Antigravity IDE 對話視窗即可啟動自動化流程。

> **Step 0（前置版本確認）**：換新電腦或剛升級全域技能時，請先確保該電腦的 `~/.gemini/config` 已更新至最新版（Windows 執行 `powershell -ExecutionPolicy Bypass -File "$HOME\.gemini\config\scripts\sync-config.ps1"`；macOS/Linux 執行 `bash "$HOME/.gemini/config/scripts/sync-config.sh"`）。該工具會完整保留您的個人自建技能與 `mcp_config.json`。

---

## 情境 1：全新專案從零開發 (Brand-New Project)
> **適用時機**：建立全新專案，由 AI 協助初始化架構、建立 Git、綁定同名 GitHub 私人倉庫並設定工程防護基線。

### 複製下方提示詞：
```text
我要從零開始建立一個全新工程專案（[STRICT] 專案初始化流程），請依全域工程規範執行建置：

【專案基本資料】
- 專案名稱：XXXX_專案名稱
- 對應 GitHub 私人倉庫：https://github.com/XXXX_GITHUB帳號/XXXX_專案名稱.git
- 目標技術棧：XXXX_程式語言與硬體架構（可單一或混合多模式架構，例如：C# WPF + Rust 高效能解析核心 / C++ / Rust / ARM MCU Firmware / Verilog RTL）
- 效能與架構評估需求：XXXX_是否評估多語言混合開發（例如 UI 用 C# WPF、資料解析或演算法核心用 Rust `cdylib` 透過 `#[repr(C)]` P/Invoke 加速；若為單一語言填「單一技術棧」）
- 核心功能目標：XXXX_簡要描述系統主要功能與目標
- 通訊與外設介面：XXXX_通訊介面（例如：USB 3.0 FIFO / UART / PCIe / I2C / 無）

【請依序執行以下流程】
0. （前置確認）確認本機 ~/.gemini/config 已同步至最新 V2 技能庫（若落後遠端請先提醒執行 sync-config.ps1 / sync-config.sh）；若需求適合多語言混合開發（如 C# + Rust），先於方案階段簡要評估介面切分與 FFI ABI 邊界。
1. 在本機專案目錄執行 git init，依技術棧自動建立標準 .gitignore，並套用跨技術棧雙層防耗能衛生機制（Profiles 支援多選，如 `CSharp,Rust` 或 `CPP,Firmware,RTL`）：
   powershell.exe -ExecutionPolicy Bypass -File "$HOME\.gemini\config\scripts\apply-project-hygiene.ps1" -ProjectRoot . -Profiles XXXX_技術棧Profile(CSharp|BCB|CPP|Rust|Firmware|RTL) -Apply
   （產生 .antigravityignore 與本機一鍵收尾腳本）。
2. 建立專案骨幹、README.md、Change_Log.md（初始化第一筆記錄）、docs/Feature_Map.md 與 VerificationCoverageMatrix.md。
3. 建立「雙層記憶架構」：
   - 完整模組導覽地圖、核心架構邊界與三級事實基準（Tier 1 > Tier 2 > Tier 3）寫入 docs/Project_Index.md。
   - 根目錄 GEMINI.md 強制精簡至 <= 1200 字元（僅留專案目標、核心紅線與「需要查架構時先讀 docs/Project_Index.md」之指標）。
   - 依 `verification-harness-builder` 規範於 `.agents/skills/verify-XXXX_專案名稱/` 建立專案專屬驗證技能（description 禁含泛用自動觸發字眼），並於專案的 verify 腳本**內建自包含檢查**（「GEMINI.md <= 1200 字元」與「.antigravityignore 存在」，不寫死外部 `$HOME\.gemini\config` 依賴，確保跨機可攜）。
4. 建立初始專案骨幹與 Hello World / Loopback 驗證結構，實跑自動化驗證槓桿完成 Stage 1 驗證。
5. 綁定同名 GitHub 遠端私人倉庫並執行首次推送：
   git add .
   git commit -m "first commit: initialize XXXX_專案名稱 with engineering governance"
   git branch -M main
   git remote add origin https://github.com/XXXX_GITHUB帳號/XXXX_專案名稱.git
   git push -u origin main
6. 依 `[STRICT]` 審核報告簡潔總結建置結果、驗證命令與遠端推送狀態。
```

---

## 情境 2：既有本地舊專案轉移納管 (Legacy Project Onboarding)
> **適用時機**：本機已有現成軟體、韌體或 RTL 代碼，需由 AI 執行唯讀逆向分析、產出架構與通訊文件，並推送到同名 GitHub 私人倉庫納管。

### 複製下方提示詞：
```text
我要將本地既有的舊專案納管至 GitHub（[STRICT] 專案納管與唯讀逆向流程），請你進行系統架構分析並產出基準技術文件。
【注意：本次為純唯讀分析與文件產出，絕不可修改或刪除任何既有程式碼、RTL 或組態檔！】

【專案基本資料】
- 本地專案名稱：XXXX_舊專案名稱
- 對應 GitHub 私人倉庫：https://github.com/XXXX_GITHUB帳號/XXXX_舊專案名稱.git
- 硬體/RTL 目錄與模組：XXXX_硬體代碼目錄與核心模組（例如：rtl/ 資料夾下的 Top 模組，無則填無）
- 軟體專案名稱與目錄：XXXX_軟體代碼目錄與主應用（例如：src/ 桌面工具或韌體代碼）
- 軟硬體傳輸介面：XXXX_通訊協定與實體介面（例如：USB / FTDI FIFO / Register 讀寫）
- 凍結不可動之黃金路徑：XXXX_需保留的既有介面或暫存器契約

【請依序執行以下流程】
0. （前置確認）確認本機 ~/.gemini/config 已同步至最新 V2 技能庫（若落後遠端請先提醒執行 sync-config.ps1 / sync-config.sh）。
1. 檢查本機 Git 狀態。若尚未建立 Git，先建立適當的 .gitignore（排除暫存與編譯垃圾），執行 git init 並 commit 作為原始基準版本（Baseline）；絕不額外複製整包實體備份資料夾。
2. 掃描大型暫存檔（編譯暫存、波形、.runs、bin/obj、target/），確認 .gitignore 完整防護，並套用 .antigravityignore 與本機收尾腳本（Profiles 支援多選）：
   powershell.exe -ExecutionPolicy Bypass -File "$HOME\.gemini\config\scripts\apply-project-hygiene.ps1" -ProjectRoot . -Profiles XXXX_技術棧Profile(CSharp|BCB|CPP|Rust|Firmware|RTL) -Apply -UpdateShip
3. 執行 MODE: TRACE_ONLY 深度分析（調用 software/rtl/protocol 審核技能），生成下列文件：
   - docs/01_Hardware_RTL_Architecture.md：模組階層、Clock/Reset、FSM 與資料流（若無 RTL 則略過）。
   - docs/02_Software_Architecture.md：UI/業務呼叫鏈、核心模組、通訊包裝層。
   - docs/03_Protocol_and_Register_Map.md：封包格式、Length 定義、暫存器對照表。
   - docs/04_Feature_and_Verification_Map.md：行為級 Feature Map（如何建置、觸發核心功能、預期硬證據與已知地雷）。
   - docs/Project_Index.md：完整專案導覽地圖、通訊參數與實測基準索引。
4. 在專案根目錄建立/維護「雙層記憶架構」與治理文件：
   - 根目錄 GEMINI.md 強制精簡至 <= 1200 字元：僅摘要核心紅線（Tier 1>2>3、實測先 100% 仿照再變通）與「詳細架構先讀 docs/Project_Index.md 與 docs/01~04」之單行指標，嚴禁將長篇架構表塞入 GEMINI.md。
   - 依 `verification-harness-builder` 建立 `.agents/skills/verify-XXXX_舊專案名稱/SKILL.md`（description 禁含泛用自動觸發字眼），並於專案 verify 腳本**內建自包含檢查**（「GEMINI.md <= 1200 字元」與「.antigravityignore 存在」，不寫死外部 `$HOME\.gemini\config` 依賴）。
   - 建立或追加 Change_Log.md（Append-Only 原則）：
     * 若舊專案無此檔：新建並寫入第一筆「[YYYY-MM-DD] 專案轉移納管至 GitHub，完成 FPGA/軟體/通訊架構基準文件分析」。
     * 若舊專案已有此檔：保留全部歷史紀錄，僅在最末尾追加本次納管紀錄。
   - 建立 VerificationCoverageMatrix.md：依逆向分析出之核心功能建立驗證矩陣骨幹（標記當前真實狀態或 NOT RUN）。
5. 推送到同名 GitHub 私人倉庫：
   git add .
   git commit -m "docs: import XXXX_舊專案名稱 with architecture docs, Change_Log and GEMINI.md"
   git branch -M main
   git remote add origin https://github.com/XXXX_GITHUB帳號/XXXX_舊專案名稱.git
   git push -u origin main
6. 依 `[STRICT]` 審核報告回報分析結論、文件清單與推送狀態。
```

---

## 情境 3：既有專案升級新範本規範 (Upgrade Existing AI Project)
> **適用時機**：專案原本就已在 Git/GitHub 上由 AI 協同開發，現在需要對齊最新版全域工程審核規範、Append-only 變更紀錄與專案索引 `GEMINI.md`。

### 複製下方提示詞：
```text
本專案已在 Git 納管開發中，現在需要進行「防耗能與雙層記憶架構」升級（[STRICT] 治理升級流程）。
【注意：本次升級僅限治理文件與工作流對齊，嚴禁變更任何既有商業邏輯、API 契約或 RTL 行為！】

【專案基本資料】
- 專案名稱：XXXX_專案名稱
- 當前 Git 狀態：XXXX_當前分支與遠端狀態（例如：已有 origin main，工作區乾淨）
- 既有紀錄檔位置：XXXX_既有變更紀錄路徑（例如：根目錄 Change_Log.md，若無則由 AI 新建）

【請依序執行以下流程】
0. （前置確認）確認本機 ~/.gemini/config 已同步至最新 V2 技能庫（若落後遠端請先提醒執行 sync-config.ps1 / sync-config.sh）。
1. 執行 git status 與 git diff，確認無未提交的衝突內容。
2. 建立升級安全備份標籤：
   - Windows PowerShell：`git tag "backup/pre-governance-upgrade-$(Get-Date -Format 'yyyyMMdd_HHmmss')"`
   - macOS / Linux Bash：`git tag "backup/pre-governance-upgrade-$(date +%Y%m%d_%H%M%S)"`
3. 檢視並升級專案治理文件（採雙層記憶與防耗能規範）：
   - 套用防耗能衛生檢查與初始化（補充 .antigravityignore 與升級最新 ship.ps1，Profiles 支援多選）：
     powershell.exe -ExecutionPolicy Bypass -File "$HOME\.gemini\config\scripts\apply-project-hygiene.ps1" -ProjectRoot . -Profiles XXXX_技術棧Profile(CSharp|BCB|CPP|Rust|Firmware|RTL) -Apply -UpdateShip
   - 升級為「雙層記憶架構」：將既有冗長模組導覽地圖與架構細節移入 docs/Project_Index.md；根目錄 GEMINI.md 強制精簡至 <= 1200 字元（僅留核心紅線與 Tier 1>2>3 規則，並指向 docs/Project_Index.md）。
   - 若專案已有歷史實測經驗或反直覺硬體時序，於 `.agents/skills/` 建立專案專屬技能並執行一次過時文件/複本同步掃描（清理或標註 `[DEPRECATED]`），同時確保所有專案 SKILL.md 之 description 不含「強制調用 / 自動觸發 / 自動調用」等泛用字眼。
   - 依 `verification-harness-builder` 建立 `docs/Feature_Map.md`、`.agents/skills/verify-XXXX_專案名稱/SKILL.md` 與一鍵可執行驗證腳本（內建跨機自包含的「GEMINI.md <= 1200 字元」與「.antigravityignore 存在」門檻，不寫死外部路徑），並盤點 1~3 項歷史高頻錯誤轉換為靜態檢查或回歸測試（禁止只增加文字警告）。
   - 檢查/建立 Change_Log.md：確保符合「APPEND ONLY（僅限末尾追加）」原則，記錄本次規範升級。
   - 檢查/建立 VerificationCoverageMatrix.md：依現有測試與驗證項目建立矩陣骨幹（未實跑者標記 NOT RUN）。
4. 檢查遠端倉庫與分支命名是否符合「專案名稱 1 對 1 同名映射」規範。
5. 提交並推送治理升級變更：
   git add GEMINI.md Change_Log.md VerificationCoverageMatrix.md docs/ .agents/
   git commit -m "chore: align XXXX_專案名稱 with global engineering review governance"
   git push origin main
6. 依 `[STRICT]` 審核報告回報升級結果（含 `apply-project-hygiene.ps1 -AuditOnly` 前後字元數對比）。
```
