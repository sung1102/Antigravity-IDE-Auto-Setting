# Antigravity-IDE-Auto-Setting

本倉庫存放 Antigravity / Antigravity IDE 的**全域工程審核規則（Global Rules）、技能組（Global Skills）與專案導入通用提示詞手冊（Templates）**，適用於跨軟體（C# / WPF / C++ / Python）、韌體、通訊協定（USB / eDP / I2C / SPI / Register Map）與硬體 RTL（Verilog / SystemVerilog / VHDL / FPGA）專案。

---

## 一、 目錄結構

掛載至本機 `~/.gemini/config` 後，目錄結構如下：

```text
~/.gemini/config/
├── GEMINI.md                                              # 極簡全域個人偏好 (<= 300 字元；本倉索引在 docs/Repo_Index.md)
├── README.md                                              # 跨電腦掛載、架構總覽與手冊導覽
├── .gitattributes                                         # 跨平台行尾規範（.sh/.githooks=LF, .ps1/.md=CRLF）
├── .githooks/
│   └── pre-commit                                         # Git 提交自動門檻（呼叫 scripts/verify-repo.ps1）
├── .agents/
│   └── skills/
│       └── verify-antigravity-ide-auto-setting/
│           └── SKILL.md                                   # 本倉庫專屬自我驗證技能 (Dogfooding Lever)
├── docs/
│   ├── Repo_Index.md                                      # 本倉庫模組索引與不變量基準（維護本倉時按需讀取）
│   ├── Architecture_and_Workflow.md                       # 技能應用架構圖、Lite/Strict 模式與詳細說明
│   └── Feature_Map.md                                     # 本倉庫行為級功能與驗證地圖
├── scripts/
│   ├── sync-config.ps1                                    # Windows 無損掛載與 V1->V2 升級工具（保留自建技能與 MCP）
│   ├── sync-config.sh                                     # macOS / Linux 無損掛載與 V1->V2 升級工具
│   ├── apply-project-hygiene.ps1                          # 跨專案雙層記憶與 .antigravityignore 體檢／初始化工具
│   └── verify-repo.ps1                                    # 本倉庫一鍵靜態驗證槓桿（支援 -TrackedOnly 與 1200 字元預算門檻）
├── templates/
│   ├── project-onboarding-prompts.md                      # 三大情境專案導入與早期專案全面升級手冊 (雙層記憶 + XXXX 範本)
│   ├── GEMINI-slim-template.md                            # 專案極簡 GEMINI.md 通用範本 (<= 1200 字元)
│   ├── Project_Index-template.md                          # 專案雙層記憶 Layer 2 (docs/Project_Index.md) 通用範本
│   ├── ship-template.ps1                                  # 本地一鍵驗證 + git status/commit/push 收尾腳本範本
│   └── ignore/                                            # 跨技術棧 .antigravityignore 範本庫（含混合開發多選）
│       ├── common.antigravityignore
│       ├── csharp.antigravityignore
│       ├── bcb.antigravityignore
│       ├── cpp.antigravityignore
│       ├── rust.antigravityignore
│       ├── firmware.antigravityignore
│       └── rtl.antigravityignore
├── rules/
│   ├── engineering-governance.md                          # 全域 Lite/Strict 雙模式工程治理 (trigger: always_on)
│   └── 30-ui-auto-router.md                               # UI 評估與分流規範 (trigger: manual，不佔常駐配額)
└── skills/
    ├── engineering-review-orchestrator/                   # A. 主控調度技能
    │   ├── SKILL.md
    │   └── resources/
    │       ├── trace-report-template.md
    │       └── change-plan-template.md
    ├── software-architecture-review/                      # B. 軟體架構審核技能
    │   ├── SKILL.md
    │   └── resources/
    │       └── software-checklist.md
    ├── rtl-hardware-review/                               # C. RTL 與硬體審核技能
    │   ├── SKILL.md
    │   └── resources/
    │       └── rtl-checklist.md
    ├── protocol-stack-contract-review/                    # D. 通訊協定契約審核技能
    │   ├── SKILL.md
    │   └── resources/
    │       └── protocol-checklist.md
    ├── change-safety-and-verification/                    # E. 變更安全、版本備份與驗證技能
    │   ├── SKILL.md
    │   └── resources/
    │       └── verification-template.md
    ├── observed-baseline-and-ssot-sync/                   # F. 實測原樣仿照與 SSOT 回溯同步技能
    │   ├── SKILL.md
    │   └── resources/
    │       ├── baseline-ssot-checklist.md
    │       └── suspicious-behavior-report-template.md
    └── verification-harness-builder/                      # G. 專案驗證槓桿、Feature Map 與錯誤硬化技能
        ├── SKILL.md
        └── resources/
            ├── feature-map-template.md
            ├── verify-skill-template.md
            └── guardrail-snippets.md
    ├── weekly-project-review-and-roadmap/                 # H. 每週進度盤點、優化排查與下週規劃技能
    │   ├── SKILL.md
    │   ├── resources/
    │   │   ├── weekly-review-template.md
    │   │   └── automation-prompt-guide.md
    │   └── scripts/
    │       ├── collect-weekly-snapshot.ps1
    │       └── collect-weekly-snapshot.sh
    ├── release-packaging-and-changelog/                   # I. 版本發布、燒錄與執行檔追溯暨日誌生成技能
    │   ├── SKILL.md
    │   ├── resources/
    │   │   ├── release-checklist.md
    │   │   ├── release-notes-template.md
    │   │   └── release-manifest-example.json
    │   └── scripts/
    │       ├── create-release-bundle.ps1
    │       └── create-release-bundle.sh
    └── auto-ui-architect/                                 # J. 自動化專業 UI 評估、設計與對齊技能
        ├── SKILL.md
        └── references/
            └── design-matrix.md
```

---

## 二、 技能應用架構與核心流程總覽

本套件採 **「極簡全域規則（Lite 預設）＋ `[STRICT]` 顯式審查 ＋ 高門檻單一意圖技能」** 分層運作，完整架構圖與實戰路線請見 [`docs/Architecture_and_Workflow.md`](docs/Architecture_and_Workflow.md)：

```text
[GEMINI.md (極簡偏好) + rules/engineering-governance.md (Always-On, Lite/Strict 雙模式)]
        │
        ├── 日常改碼 (預設 Lite)：最小改動直接修補 + 給 1 行本機驗證/收尾指令（不載入大技能、不代跑 Git）
        ├── [STRICT] / /skill ：顯式開啟 engineering-review-orchestrator ──► 按需參考領域與安全規範
        └── 專項任務 (單獨觸發，嚴禁連鎖)：
              ├── verification-harness-builder（建立驗證槓桿 / Feature Map）
              ├── weekly-project-review-and-roadmap（唯讀快照 + 週報規劃）
              ├── release-packaging-and-changelog（Clean Gate + SHA256 + Release Notes）
              └── auto-ui-architect（UI 美化與 DESIGN.md 對齊；30-ui-auto-router.md 為 manual）
```

> **本地一鍵收尾與專案防耗能體檢**：
> - 跨專案體檢（唯讀，含檢查既有 `ship.ps1` 是否為舊版）：`powershell.exe -ExecutionPolicy Bypass -File "$HOME\.gemini\config\scripts\apply-project-hygiene.ps1" -ProjectRoot . -Profiles CSharp -AuditOnly`
> - 產生／補齊 `.antigravityignore` 與安裝／升級本地 `ship.ps1`：改用 `-Apply -UpdateShip`（Profiles 支援多選，如 `CSharp,Rust` 或 `CPP,Firmware,RTL`）。
> - 或手動複製 `templates/ship-template.ps1` 為目標專案的 `ship.ps1`（放在目標專案的 `scripts\` 目錄下），本機一鍵串接驗證腳本、`git status`、`git commit` 與 `git push`，把收尾過程降為 0 次 AI 工具往返。

---

## 三、 如何使用「專案導入通用提示詞手冊」

當您要啟動專案時，打開 `~/.gemini/config/templates/project-onboarding-prompts.md`，依情境複製範本，填入對應的專案資訊即可：

| 情境編號 | 適用場景 | 核心動作 |
|---|---|---|
| **情境 1** | 全新專案開發 | 套用 `apply-project-hygiene.ps1 -Apply`（`.antigravityignore` + `<專案>/scripts/ship.ps1`）、建立雙層記憶（`GEMINI.md <= 1200` 字元 ＋ `docs/Project_Index.md`）、`docs/Feature_Map.md` 與 `.agents/skills/verify-*` |
| **情境 2** | 舊專案納管至 GitHub | Git 基準建置、套用 `.antigravityignore` 與 `ship.ps1`、`[STRICT]` 唯讀逆向產出 `docs/` `01~04` 與 `docs/Project_Index.md`、精簡 `GEMINI.md` 與 `.agents/skills/verify-*` |
| **情境 3** | 早期專案防耗能全面升級 | `apply-project-hygiene.ps1` 體檢與初始化、將過長 `GEMINI.md` 拆分為 `<= 1200` 字元 ＋ `docs/Project_Index.md`、淨化專案技能觸發詞與補齊驗證門檻 |

所有範本內的 `XXXX` 均為填空佔位符，替換為實際名稱後直接貼入 Antigravity IDE 對話框即可執行。

---

## 四、 工程安全與版本回滾原則（Git 優先，嚴禁重複實體拷貝）

日常開發或變更時，全域技能遵循嚴格互斥的回滾原則：
1. **以 Git 分支/標籤為唯一回滾機制**：
   - 只要專案已具備 Git 或即將初始化 Git，**一律使用 Git 分支（`backup/<Project_Key_Name>_YYYYMMDD_HHMMSS`）或標籤作為備份回滾點，嚴禁在本地硬碟複製任何實體備份資料夾**（避免大型 FPGA/桌面應用耗損磁碟空間與 I/O）。
2. **實體資料夾備份之唯一例外**：
   - 僅當專案無 Git 且使用者明確指示不使用 Git 時，才允許建立本機帶時間戳的實體資料夾備份作為最後保底手段。

---

## 五、 跨電腦首次掛載與 V1 → V2 升級（不刪除自建技能與 MCP）

請記住一個核心順序：**先更新電腦上的 `~/.gemini/config`（共用大腦），再去開各專案套用提示詞**。
本倉庫內建跨平台無損同步工具（`scripts/sync-config.ps1` / `scripts/sync-config.sh`），會**完整保留**該電腦原有的 `mcp_config.json`、`config.json`、`plugins/`、`projects/` 以及**未與官方撞名的個人自建技能（如 `skills/<your-custom-skill>/`）**，不再整包搬走資料夾。

### 情況 A：已用 Git 掛載過舊版（V1 → V2 一鍵升級）
直接在該電腦執行一行同步工具即可升級並自動啟用 `.githooks` 與驗證（`-TrackedOnly` 會忽略您的額外自建技能，不會誤報錯誤）：
- **Windows (PowerShell)**：
  ```powershell
  powershell -ExecutionPolicy Bypass -File "$HOME\.gemini\config\scripts\sync-config.ps1"
  ```
- **macOS / Linux (Bash)**：
  ```bash
  bash "$HOME/.gemini/config/scripts/sync-config.sh"
  ```
*(若該電腦曾直接修改過官方追蹤檔，工具會安全中止並列出清單保護您的修改；確認覆蓋升級可加上 `-BackupOnLocalModify` / `--backup-on-local-modify` 先自動備份再升級。)*

### 情況 B：全新電腦，或曾經手動複製舊版 V1（沒有 `.git`）的電腦
執行下方單行指令，會先下載至暫存並**原位無損接管 `~/.gemini/config`**（僅備份撞名的舊版官方檔至 `~/.gemini/backup_pre_mount_*`，自建技能與 `mcp_config.json` 原封不動）：
- **Windows (PowerShell)**：
  ```powershell
  $t="$env:TEMP\agy-cfg-$(Get-Date -Format 'yyyyMMddHHmmss')"; git clone https://github.com/sung1102/Antigravity-IDE-Auto-Setting.git $t; if ($LASTEXITCODE -eq 0) { powershell -ExecutionPolicy Bypass -File "$t\scripts\sync-config.ps1" }; if (Test-Path $t) { Remove-Item -Recurse -Force $t }
  ```
- **macOS / Linux (Bash)**：
  ```bash
  t="$(mktemp -d)" && git clone https://github.com/sung1102/Antigravity-IDE-Auto-Setting.git "$t" && bash "$t/scripts/sync-config.sh" && rm -rf "$t"
  ```

### 情況 C：分享給他人／團隊其他開發者使用
- 由於 `https://github.com/sung1102/Antigravity-IDE-Auto-Setting.git` 為私人倉庫，對方電腦須具備存取權限（或指定內部鏡像／隨身碟路徑）：
  ```powershell
  powershell -ExecutionPolicy Bypass -File ".\scripts\sync-config.ps1" -RepoUrl "<團隊倉庫網址或本機路徑>"
  ```

---

## 六、 維護本規則庫與手動自檢

- **修改規則、技能或範本後跑一鍵自檢**（Windows PowerShell 5.1+；已啟用 `.githooks/pre-commit` 時 `git commit` 亦會自動攔截）：
  ```powershell
  powershell.exe -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1
  ```
- **本地一鍵驗證＋提交＋推送**（免卡 git 分頁器）：
  ```powershell
  powershell.exe -ExecutionPolicy Bypass -File .\templates\ship-template.ps1 -ProjectRoot . -CommitMessage "chore: update config" -Push
  ```

---

## 七、 每週專案進度盤點、優化排查與下週規劃（單獨觸發，含 `/automation` 排程）

在目標專案視窗中，**明確要求**「幫我盤點這週進度、排查優化項目並排出下週計畫」或呼叫 `/weekly-project-review-and-roadmap` 時，系統才會**單獨**啟動 `weekly-project-review-and-roadmap`（嚴禁連帶觸發其他技能）：

1. **一鍵唯讀快照蒐證（不改動任何產品程式碼）**：
   自動執行 `collect-weekly-snapshot.ps1` / `.sh`，掃描近 7 天 Git 提交、`backup/*` 未清理分支、`Change_Log.md`、`VerificationCoverageMatrix.md` 中仍為 `FAIL / BLOCKED / NOT RUN` 的缺口、`docs/Feature_Map.md` 漂移狀態與全專案 `TODO / FIXME / HACK / [DEPRECATED]` 技術債。
2. **實跑驗證與深度優化檢查**：
   執行該專案的驗證槓桿確認當週健康基準，並依技術棧（軟體 / RTL / 協定）提出分級的 `P0 / P1 / P2` 優化清單與可直接執行的下週步驟計畫。
3. **進階搭配 `/automation` 全自動週報**：
   若希望每週固定時段（例如週五 17:00 或週一 09:00）於背景自動產出週報至目標專案的 `docs/weekly/YYYY-Www.md`，可於 IDE 輸入 `/automation`，並直接套用 [`skills/weekly-project-review-and-roadmap/resources/automation-prompt-guide.md`](skills/weekly-project-review-and-roadmap/resources/automation-prompt-guide.md) 內的自包含排程範本。

---

## 八、 版本發布打包、燒錄與執行檔追溯暨更新紀錄（單獨觸發）

當軟體（`.exe` / `.msi` / `.zip`）、韌體（`.hex` / `.bin` / `.elf`）或 FPGA RTL（`.bit` / `.mcs` / `.sof` / `.ltx`）準備發版打包時，**明確要求**「準備發版打包 `vX.Y.Z`、核對相容性與 Release Notes」或呼叫 `/release-packaging-and-changelog`，系統才會**單獨**啟動 [`skills/release-packaging-and-changelog/SKILL.md`](skills/release-packaging-and-changelog/SKILL.md)（嚴禁連帶觸發其他技能）：

1. **發布門檻與雙軌追溯**：
   - 嚴格執行 Clean Worktree Gate 與領域檢查（軟體測試／內嵌版號；RTL 須確認 STA `WNS >= 0`, `TNS == 0` 與 `HW_VER`/`GIT_HASH` 暫存器）；尚未實體上板驗證者自動標示 `-rc.N` 並誠實列為 `NOT RUN` / `BLOCKED`。
   - 支援 SW / FW / RTL 各自獨立演進，同時以系統統一 Release Tag 與 **SW ↔ FW ↔ RTL 相容矩陣** 鎖定最低匹配下限。
2. **一鍵打包、SHA-256 校驗與自動生成 Manifest／草稿**：
   - **Windows (PowerShell)**：
     ```powershell
     powershell -ExecutionPolicy Bypass -File "$HOME\.gemini\config\skills\release-packaging-and-changelog\scripts\create-release-bundle.ps1" -ProjectRoot . -Version v1.2.0 -ArtifactPaths ".\build\App.exe,.\fpga\out\top.bit,.\fpga\out\top.mcs"
     ```
   - **macOS / Linux (Bash)**：
     ```bash
     bash "$HOME/.gemini/config/skills/release-packaging-and-changelog/scripts/create-release-bundle.sh" . v1.2.0 ./build/app ./fpga/out/top.bit ./fpga/out/top.mcs
     ```
   - 大型二進位交付包輸出至已 `.gitignore` 排除的 `releases/<Project>_<Version>/`（不汙染 Git 歷史），同時自動產出 `SHA256SUMS.txt`、`release-manifest.json` 與自上次 Tag 以來提交軌跡之 `Release_Notes_DRAFT.md`。
3. **正式 Release Notes、Append-Only `Change_Log.md` 與 Annotated Tag**：
   - 依 [`skills/release-packaging-and-changelog/resources/release-notes-template.md`](skills/release-packaging-and-changelog/resources/release-notes-template.md) 產出存於目標專案 `<ProjectRoot>/docs/releases/<Version>_Release_Notes.md` 的更新說明與 5 分鐘回滾 SOP，同步以 **APPEND ONLY** 追加 `Change_Log.md` 並建立 `git tag -a <Version>`（搭配 GitHub CLI 時可由使用者或授權流程上傳至 GitHub Releases）。

---

## 九、 專業 UI 設計與對齊（`auto-ui-architect`，手動單獨觸發）

[`rules/30-ui-auto-router.md`](rules/30-ui-auto-router.md) 已設為 `trigger: manual`（不常駐佔用配額）。僅當使用者明確要求進行介面美化翻新、設計系統對齊或直接呼叫 `/auto-ui-architect` 時，才單獨啟動 [`skills/auto-ui-architect/SKILL.md`](skills/auto-ui-architect/SKILL.md)（含 [`skills/auto-ui-architect/references/design-matrix.md`](skills/auto-ui-architect/references/design-matrix.md)），嚴禁連帶觸發其他技能，亦不得改動既有業務邏輯與 API 綁定：

1. **局部微調（Fast-Track）**：只要求調整單一字級、顏色或間距等局部樣式時，對齊 `DESIGN.md` / Design Tokens 直接修改完修，不輸出冗長評分報告。
2. **既有介面升級（模式 A）**：提及畫面不好看、雜亂、跑版、想去 AI 味或變專業時，先依 5 大維度執行 **100 分制量化診斷**，於邏輯凍結護欄下修正並複評至 **85 分以上**（單維度不低於 15 分）。
3. **既有專案新功能擴充（模式 B）**：新增頁面、面板、卡片或彈窗時，強制讀取並繼承專案根目錄 `DESIGN.md` 與既有 Tokens（若無則先反推抽離基準），確保新舊介面風格 100% 一致並回寫新共用元件規範。
4. **全新專案自動定調（模式 C）**：依功能說明與 `README.md` 自動匹配專業設計原型（精密硬體觸控風 / 高密度技術儀表風 / 現代極簡商務風 / 編輯排版極簡風），產出 `DESIGN.md` 與核心畫面。
5. **非視覺任務自動休眠**：純後端 API、資料庫、韌體、演算法或 CLI 任務完全不觸發，亦不在非前端專案建立 `DESIGN.md`。

---

## 十、 日常自然語言提問技巧與早期專案升級

1. **日常 Lite 快車道（90% 開發場景，省下 65%–80% 配額）**：
   - **提問方式**：直接用自然語言說具體檔案／現象與目標，例如：「`I2cMasterViewModel.cs` 的 `PreviewBatchPlan` 這裡少檢查 null，幫我補上最小防護就好」，結尾可補充「我自己跑驗證」；不需加上 `[STRICT]`。
   - **結果**：AI 直接最小修改、不載入大型 `SKILL.md`、不輸出 7 大冗長區塊、不代跑 Git 分支或長腳本，只給 1 行本地驗證指令。
2. **`[STRICT]` 顯式嚴格審查（關鍵節點再用）**：
   - **提問方式**：明確輸入 `[STRICT]`、`/engineering-review-orchestrator`，或白話說「請啟動嚴格審核／深度審查」；例如：「`[STRICT]` 先唯讀追蹤 FT601Q USB 封包長度與 eDP AUX 超時的原因，不要改碼」。
3. **專項技能單獨點名（嚴禁連鎖觸發）**：
   - 美化畫面：「幫我把這個 Web 設定頁做 UI 美化翻新（或 `/auto-ui-architect`）」
   - 週報健檢：「幫我盤點這週進度與下週規劃（或 `/weekly-project-review-and-roadmap`）」
   - 發版打包：「準備發版打包 `v1.2.0` 與 Release Notes（或 `/release-packaging-and-changelog`）」
   - 驗證框架：「幫這個專案建立驗證框架與 Feature Map（或 `/verification-harness-builder`）」
4. **早期已採用舊規範的專案如何全面升級**：
   - Step 1：先於本機更新全域大腦（`scripts/sync-config.ps1`）並在 IDE **Customizations → Plugins** 關閉 **Swarm**。
   - Step 2：在目標舊專案目錄先唯讀體檢：`powershell.exe -ExecutionPolicy Bypass -File "$HOME\.gemini\config\scripts\apply-project-hygiene.ps1" -ProjectRoot . -Profiles CSharp -AuditOnly`（依技術棧選用或多選 `CSharp` / `BCB` / `CPP` / `Rust` / `Firmware` / `RTL`）。
   - Step 3：加上 `-Apply -UpdateShip` 自動產生／合併 `.antigravityignore` 並安裝／升級最新無分頁卡死版之本地收尾腳本（目標專案內的 `ship.ps1`）。
   - Step 4：若舊專案 `GEMINI.md > 1200` 字元，透過 `templates/project-onboarding-prompts.md` 的**情境 3**提示詞（搭配 `templates/GEMINI-slim-template.md` 與 `templates/Project_Index-template.md`）請 AI 拆為雙層記憶（`GEMINI.md <= 1200` 字元 ＋ `docs/Project_Index.md`），並清除專案 `.agents/skills/*/SKILL.md` Frontmatter 內的泛用自動觸發字眼，於專案驗證腳本內建跨機自包含的 `GEMINI.md <= 1200` 與 `.antigravityignore` 門檻。
