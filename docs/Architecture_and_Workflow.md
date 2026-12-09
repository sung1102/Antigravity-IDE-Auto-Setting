# 技能應用架構流程與使用詳解 (Architecture & Workflow Guide)

本文件說明 `Antigravity-IDE-Auto-Setting` 各層規則、10 大全域技能與專案在地驗證資產之間的**架構分工、工作模式切換（MODE）、五階段閉環流程、實戰導入路線與護欄連動機制**。

---

## 一、 系統總體分層架構

本套件採用 **「極簡全域紅線（Lite 預設）＋ 顯式 Strict 審查 ＋ 單一意圖按需載入技能（Progressive Disclosure）＋ 專案在地驗證槓桿」** 的四層架構：

```mermaid
flowchart TD
    L0["Layer 0: 極簡常駐層 (<= 1,200 字元)\nGEMINI.md + rules/engineering-governance.md (Lite/Strict)"] -->|"日常改碼: 預設 Lite 快車道"| LITE["直接最小修改 + 提供 1 行本地驗證指令"]
    L0 -->|"[STRICT] / /skill / 明確要求嚴格審查"| L1["Layer 1: 主控協調中樞\nskills/engineering-review-orchestrator/"]
    L1 --> L2A["Layer 2A: 領域審查三柱\nsoftware / rtl / protocol"]
    L1 --> L2B["Layer 2B: 實測基準與 SSOT 同步\nobserved-baseline-and-ssot-sync"]
    L1 --> L2C["Layer 2C: 變更安全與回滾驗證\nchange-safety-and-verification"]
    L0 -->|"明確要求專項任務 (單獨觸發)"| L2D["Layer 2D: 專項技能 (不連鎖)\nverification-harness / weekly / release / auto-ui"]
    L2A --> L3["Layer 3: 專案在地驗證資產\ndocs/Feature_Map.md + .agents/skills/verify-<project>/"]
    L2D --> L3
    L2C --> L4["Layer 4: 自動化硬性門檻\nscripts/verify + templates/ship-template.ps1 + .githooks/pre-commit"]
    L3 --> L4
```

### 各層職責邊界
1. **Layer 0（極簡常駐層）**：`GEMINI.md`（僅個人語言與最小修改偏好；本倉自身索引放 `docs/Repo_Index.md`）與 `rules/engineering-governance.md`（Lite 預設快車道 / `[STRICT]` 顯式閘道）。`rules/30-ui-auto-router.md` 採 `trigger: manual` 不佔常駐配額。
2. **Layer 1（中樞層）**：`engineering-review-orchestrator` 僅於 `[STRICT]`、`/engineering-review-orchestrator` 或明確要求嚴格／深度審查時載入，禁止在日常小修中自動展開。
3. **Layer 2（專業與專項層）**：領域審查與 `change-safety` / `observed-baseline` 僅於 `[STRICT]` 或明確審查時按需參考；`auto-ui-architect`、`verification-harness-builder`、`weekly-project-review-and-roadmap`、`release-packaging-and-changelog` 僅於明確要求對應專項任務時單獨觸發，禁止連鎖呼叫。
4. **Layer 3 & 4（專案落地與本地收尾層）**：透過 `docs/Feature_Map.md`、`.agents/skills/verify-<project>/`、本地 `ship.ps1`（`templates/ship-template.ps1`）與 Git Pre-Commit Hook 進行決定性檢查，省下 AI 終端機收尾往返。

---

## 二、 雙模式工作流（Lite 日常快車道 vs `[STRICT]` 五階段閉環）

- **預設 Lite 模式（日常改碼／問答）**：不主動載入大型 `SKILL.md`、不強迫輸出 7 大區塊、不代跑 Git 收尾或長腳本；直接最小必要修改並附上 1 行本地驗證／收尾指令（可用 `<專案>/scripts/ship.ps1`）。若研判跨層風險過高，僅用 1 行詢問使用者是否切換 `[STRICT]`。
- **`[STRICT]` 顯式模式（五階段標準閉環）**：僅於使用者明確輸入 `[STRICT]`、`/engineering-review-orchestrator` 或要求「嚴格審核／深度審查」時啟用，開頭標示 `MODE` 並依下列狀態機推進：

```mermaid
flowchart LR
    U["使用者提出問題或需求"] --> P1["Phase 1: Intake 專案理解\n(先讀 GEMINI.md / docs / 實測證據)"]
    P1 -->|"需求模糊 / 多互斥方案 /\n涉及協定與凍結介面"| PLAN["MODE: PLAN_ONLY\n(Phase 3 方案規劃與驗收定義)"]
    P1 -->|"異常原因不明 / 跨層 /\n硬體時序 / 併發風險"| TRACE["MODE: TRACE_ONLY\n(Phase 2 唯讀追查與證據分級)"]
    TRACE -->|"根因已確認 (CONFIRMED)\n或對實測流程有疑慮"| PLAN
    PLAN -->|"使用者確認核准且風險可控"| IMPL["MODE: IMPLEMENT\n(Phase 4 Git 備份分支 -> 小步修改)"]
    IMPL --> VER["MODE: VERIFY_ONLY\n(Phase 5 實跑驗證槓桿 -> SSOT 掃描)"]
    VER -->|"發現失敗 (FAIL) ->\n停止並回報 First Root Failure"| TRACE
    VER -->|"驗證通過 (PASS) +\n重複錯誤硬化為門檻"| DONE["Append Change_Log & 更新驗證矩陣"]
```

### 四種 MODE 觸發與嚴格禁令

| MODE | 觸發條件 | 允許動作 | 絕對禁止事項 |
|---|---|---|---|
| `TRACE_ONLY` | 原因不明的 Bug、跨層異常、硬體時序疑慮，或僅描述症狀未要求改碼 | 唯讀追蹤檔案/Symbol/Log、區分 `CONFIRMED` / `INFERRED` / `UNKNOWN` | **禁止猜測性修改任何產品程式碼或 RTL** |
| `PLAN_ONLY` | 需求含糊、存在多方案取捨、可能改動凍結黃金路徑、或懷疑抓包/實測步驟冗餘 | 產出候選方案、影響範圍、`Suspicious Behavior Report` 與可量測驗收標準 | **禁止先斬後奏擅自增刪實測控制步驟** |
| `IMPLEMENT` | 需求與邊界明確且已取得執行授權 | 先建 Git 備份分支/Tag → 分階段最小變更 → 保持乾淨 Diff（Unslop） | **禁止在 Git 專案複製實體備份資料夾**；禁止順手改寫無關檔案 |
| `VERIFY_ONLY` | 要求執行測試、模擬、Lint、檢查 Diff 或結案驗收 | 執行驗證腳本/Sim/UI 工具、比對 `Feature_Map.md`、更新紀錄 | **禁止修改產品碼掩蓋測試失敗**；未實跑項目不得宣稱 `PASS` |

---

## 三、 10 大全域技能 ＋ 1 在地技能詳解

| 技能名稱 | 觸發時機與定位（高門檻單一意圖） | 搭配之關鍵模板 / 清單 | 核心防呆規則與連動 |
|---|---|---|---|
| `engineering-review-orchestrator` | **主控審查（`[STRICT]`）**：僅於輸入 `[STRICT]`、`/engineering-review-orchestrator` 或明確要求嚴格／深度審查時載入 | `skills/engineering-review-orchestrator/resources/trace-report-template.md`、`skills/engineering-review-orchestrator/resources/change-plan-template.md` | 負責專案類型識別、MODE 判定、Phase 1–5 調度與 7 區塊輸出格式；日常修 Bug 禁止自動觸發 |
| `software-architecture-review` | **軟體與桌面 UI 審查（`[STRICT]`）**：僅於 `[STRICT]`、`/software-architecture-review` 或明確要求軟體架構審查時使用 | `skills/software-architecture-review/resources/software-checklist.md` | 查呼叫鏈、非同步 `CancellationToken`/鎖、`IDisposable`、UI `Dispatcher` 與錯誤硬化至 `.editorconfig`/Analyzer |
| `rtl-hardware-review` | **硬體與 FPGA 審查（`[STRICT]`）**：僅於 `[STRICT]`、`/rtl-hardware-review` 或明確要求 RTL／時脈／CDC 審查時使用 | `skills/rtl-hardware-review/resources/rtl-checklist.md` | 查 Clock/Reset/CDC/RDC、握手 `valid/ready`、位寬符號、`<=` vs `=`、Latch 與 `verilator`/Batch Sim 硬化 |
| `protocol-stack-contract-review` | **通訊協定契約審查（`[STRICT]`）**：僅於 `[STRICT]`、`/protocol-stack-contract-review` 或明確要求協定對齊檢查時使用 | `skills/protocol-stack-contract-review/resources/protocol-checklist.md` | 查單一正式通道、Length 單位與對齊、TL ACK vs AL 語義完成、分片重組、暫存器副作用與 Golden Trace Replay |
| `observed-baseline-and-ssot-sync` | **實測基準與 SSOT 同步（`[STRICT]`）**：僅於 `[STRICT]`、`/observed-baseline-and-ssot-sync` 或明確進行抓包對齊／SSOT 檢查時使用 | `skills/observed-baseline-and-ssot-sync/resources/baseline-ssot-checklist.md`、`skills/observed-baseline-and-ssot-sync/resources/suspicious-behavior-report-template.md` | **先 100% 原樣仿照，後外層變通**；有可疑停 `PLAN_ONLY` 提報；修正確認後回溯同步舊檔與複本 |
| `change-safety-and-verification` | **變更安全與驗證流程（`[STRICT]`）**：僅於 `[STRICT]`、`/change-safety-and-verification` 或明確要求完整安全／驗證流程時使用 | `skills/change-safety-and-verification/resources/verification-template.md` | **Git 優先備份（嚴禁實體拷貝）**、最小純淨 Diff、`Change_Log` Append-Only、`Regression` vs `New Behavior` 證據分離；Lite 下僅提示指令不代跑 |
| `verification-harness-builder` | **驗證槓桿與硬化（專項單獨觸發）**：僅於明確要求建立驗證框架、Feature Map、錯誤硬化或 `/verification-harness-builder` 時使用 | `skills/verification-harness-builder/resources/feature-map-template.md`、`skills/verification-harness-builder/resources/verify-skill-template.md`、`skills/verification-harness-builder/resources/guardrail-snippets.md` | 為專案產出 `docs/Feature_Map.md`、`.agents/skills/verify-<project>/` 與 `GEMINI.md <= 1200` / `.antigravityignore` 門檻；嚴禁連鎖觸發其他技能 |
| `weekly-project-review-and-roadmap` | **每週盤點與路線規劃（專項單獨觸發）**：僅於明確要求盤點本週進度、週報、下週規劃或 `/weekly-project-review-and-roadmap` 時使用 | `skills/weekly-project-review-and-roadmap/resources/weekly-review-template.md`、`skills/weekly-project-review-and-roadmap/resources/automation-prompt-guide.md`、`skills/weekly-project-review-and-roadmap/scripts/collect-weekly-snapshot.ps1` | 嚴守唯讀不改產品碼；先跑快照腳本再產出 `P0~P2` 優化清單與下週規劃；嚴禁連鎖觸發其他技能 |
| `release-packaging-and-changelog` | **發布打包與更新日誌（專項單獨觸發）**：僅於明確要求發版打包、建立發行包或 `/release-packaging-and-changelog` 時使用 | `skills/release-packaging-and-changelog/resources/release-checklist.md`、`skills/release-packaging-and-changelog/resources/release-notes-template.md`、`skills/release-packaging-and-changelog/resources/release-manifest-example.json`、`skills/release-packaging-and-changelog/scripts/create-release-bundle.ps1` | Clean Worktree Gate；二進位輸出至 `.gitignore` 排除目錄；產出 `SHA256SUMS`、相容矩陣、Release Notes、Append-Only `Change_Log` 與 Annotated Tag |
| `auto-ui-architect` | **UI 評估與風格對齊（專項單獨觸發）**：僅於明確要求介面美化翻新、視覺定調或 `/auto-ui-architect` 時使用 | `skills/auto-ui-architect/references/design-matrix.md`、`rules/30-ui-auto-router.md` | `30-ui-auto-router.md` 為 `manual`；Fast-Track / 模式 A / B / C 分流；邏輯凍結護欄嚴禁改動 API 與事件綁定；嚴禁連鎖觸發 |
| `verify-antigravity-ide-auto-setting` | **本倉庫自我驗證（在地槓桿）**：修改本全域設定庫後執行 | `scripts/verify-repo.ps1`、`.githooks/pre-commit`、`docs/Feature_Map.md` | 驗證 Rules/Skills Schema、連結完整性、SSOT、`always_on <= 1200` 字元預算與 Pre-Commit Hook |

---

## 四、 專案導入與「差分增量升級」實戰路線

> **Step 0 前置鐵則（跨電腦必看）**：開工前請先確認該台電腦的 `~/.gemini/config` 已透過 `scripts/sync-config.ps1`（Windows）或 `scripts/sync-config.sh`（macOS/Linux）升級至最新 V2，才能確保提示詞所調用的技能都已就位（不會刪除個人自建技能與 `mcp_config.json`）。

依照專案所處狀態，建議於**該專案自己的獨立工作區視窗**執行對應流程（詳見 `templates/project-onboarding-prompts.md`）：

1. **情境 1 — 全新專案從零開發**
   - `git init` ＋ `.gitignore` ＋ 執行 `scripts/apply-project-hygiene.ps1 -ProjectRoot . -Profiles <...> -Apply`（產生 `.antigravityignore` 與 `<專案>/scripts/ship.ps1`）→ 建立雙層記憶（`GEMINI.md <= 1200` 字元 ＋ `docs/Project_Index.md`）、`docs/Feature_Map.md`、`Change_Log.md`、`VerificationCoverageMatrix.md` → 設定編譯/Lint/`GEMINI.md` 預算門檻與 `.agents/skills/verify-<project>/` → 實跑 Stage 1 驗證後推送。
2. **情境 2 — 本機既有舊專案納管至 GitHub**
   - 先做 Git Baseline（不複製實體備份資料夾）＋ 套用 `apply-project-hygiene.ps1 ... -Apply` → `[STRICT]` 執行 `MODE: TRACE_ONLY` 唯讀逆向分析，產出 `docs/01~03`（RTL/軟體/協定）、`docs/04_Feature_and_Verification_Map.md` 與 `docs/Project_Index.md` → 建置精簡 `GEMINI.md`（`<= 1200` 字元）、`.agents/skills/verify-<project>/`、`Change_Log.md` 與 `VerificationCoverageMatrix.md`。
3. **情境 3 — 早期已採用規範專案「防耗能全方面升級（Delta Upgrade）」**
   - **不推翻舊有 `docs/01~03` 與歷史紀錄**！先更新本機 `~/.gemini/config`（`sync-config.ps1`）並關閉 Swarm 外掛，再針對舊專案執行 4 步增量升級：
     1. 執行 `scripts/apply-project-hygiene.ps1 -ProjectRoot <專案> -Profiles <CSharp|BCB|CPP|Rust|Firmware|RTL> -AuditOnly` 盤點缺口，確認後改用 `-Apply -UpdateShip` 自動產生／補齊 `.antigravityignore` 並升級 `<專案>/scripts/ship.ps1`；
     2. **雙層記憶拆解**：將舊專案過長（`> 1200` 字元）的 `GEMINI.md` 架構索引搬移至 `docs/Project_Index.md`，根目錄 `GEMINI.md` 瘦身至 `<= 1200` 字元（僅留核心紅線、Tier 1>2>3 與指向 `docs/Project_Index.md`）；
     3. 檢查專案 `.agents/skills/*/SKILL.md` 的 `description`，移除「強制調用 / 自動觸發 / 自動調用」等寬鬆字眼，改為顯式或單一意圖觸發；
     4. 於目標專案 `<專案>/scripts/verify.ps1` 內建跨機自包含的 `GEMINI.md <= 1200` 字元與 `.antigravityignore` 存在檢查（不寫死依賴外部路徑，僅於本機存在 `apply-project-hygiene.ps1` 時選用呼叫）。

---

## 五、 與 Antigravity 內建能力協同建議

- **跨層大專案追查（`TRACE_ONLY`）**：善用唯讀 `research` 子代理平行追蹤上位機呼叫鏈與 FPGA RTL/協定解析路徑，防止主對話視窗被大量檔案塞滿。
- **模糊需求對齊（`PLAN_ONLY`）**：可搭配 Antigravity 的 `/plan` 或 `/grill-me` 先把規格邊界與驗收條件問透再動工。
- **Web 前端驗收（`VERIFY_ONLY`）**：搭配 `browser` 子代理實測頁面操作、DOM 渲染、Console Errors 與 Network 請求。
- **高風險獨立盲審**：大範圍修改後，建議另開乾淨上下文或子代理，僅檢視「驗收標準 ＋ `git diff` ＋ 驗證槓桿實際輸出」進行複核，降低確認偏誤。

---

## 六、 每週進度盤點與全專案優化巡檢流程

若專案需每週回顧成果、排查遺留缺口與制定下週計畫，僅於明確要求該專項任務時單獨執行 `weekly-project-review-and-roadmap`（嚴禁連帶觸發其他技能）：
1. **即時主動詢問**：在目標專案視窗提出「盤點本週進度、優化建議與下週規劃」，AI 先執行 `collect-weekly-snapshot.ps1` / `.sh` 取得近 7 天實證快照並實跑既有驗證槓桿，再對照領域清單產出 `P0/P1/P2` 優化項目與下週排程。
2. **搭配 `/automation` 定時產出**：依 `skills/weekly-project-review-and-roadmap/resources/automation-prompt-guide.md` 建立每週背景排程（如 `CRON_TZ=Asia/Taipei 0 17 * * 5`），透過首次試跑授權唯讀命令後，每週自動將週報寫入目標專案 `docs/weekly/YYYY-Www.md`。

---

## 七、 版本發布打包、燒錄與執行檔追溯暨更新紀錄流程（SW + FW + RTL）

當需要交付可執行軟體或 FPGA 燒錄檔時，`release-packaging-and-changelog` 負責把分散的編譯／綜合產物納入單一可追溯發布鏈：
1. **Clean Gate 與雙軌版本對齊**：先確認無未提交工作區改動，核對軟體建置測試與內嵌版號、RTL STA（`WNS >= 0`、`TNS == 0`）與 `HW_VER`/`GIT_HASH` 暫存器，並誠實標記尚未上板實測之 `-rc.N` 狀態。
2. **集中打包與校驗**：透過 `skills/release-packaging-and-changelog/scripts/create-release-bundle.ps1` / `.sh` 將交付物複製到不入 Git 歷史的本機發布資料夾，自動生成 `SHA256SUMS.txt`、`release-manifest.json` 與提交紀錄草稿。
3. **日誌同步與 Annotated Tag**：將正式說明存檔於目標專案 `docs/releases/<Version>_Release_Notes.md`（含 SW↔FW↔RTL 相容表與快速退版 SOP），嚴格以 Append-Only 追加至 `Change_Log.md`，最後打上 Annotated Git Tag `vX.Y.Z`（並選擇性透過 `gh release` 上傳大型二進位產物）。

---

## 八、 UI 評估與專業風格對齊流程（`auto-ui-architect`，手動單獨觸發）

為避免日常修改桌面 XAML 綁定或非前端專案誤觸發，Layer 0 的 `rules/30-ui-auto-router.md` 已設為 `trigger: manual`。僅當使用者明確要求介面美化翻新或呼叫 `/auto-ui-architect` 時才單獨執行（嚴禁連帶觸發其他技能）：
1. **環境與模式分流（Fast-Track / 模式 A / B / C）**：局部樣式微調走 Fast-Track 直接對齊現有 Token；整頁美化觸發模式 A（5 維度 100 分診斷 → 修正 → 複評達 85 分以上）；新增功能頁走模式 B 繼承 `DESIGN.md`；新專案依功能自動匹配設計原型並生成 `DESIGN.md`（模式 C）。
2. **邏輯凍結護欄**：僅接管版面、CSS/Tailwind 樣式、Design Tokens 與互動狀態，嚴禁改動既有 DOM ID、事件綁定與商業邏輯。
