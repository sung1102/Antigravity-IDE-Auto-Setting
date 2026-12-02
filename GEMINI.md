# GEMINI.md - Antigravity-IDE-Auto-Setting 專案記憶索引

本檔案為 `Antigravity-IDE-Auto-Setting`（Antigravity 全域工程審核規則與技能庫）的專案記憶與架構導覽地圖。後續 AI 進入本倉庫進行任何檢視、維護或升級時，**強制優先讀取本文件作為事實基準**，絕不盲目全盤掃描。

---

## 一、 專案核心基本資料
- **專案名稱**：`Antigravity-IDE-Auto-Setting`
- **本地掛載路徑**：`~/.gemini/config`（Windows: `%USERPROFILE%\.gemini\config`）
- **GitHub 私人倉庫**：`https://github.com/sung1102/Antigravity-IDE-Auto-Setting.git`
- **核心職責**：存放 Antigravity / Antigravity IDE 的全域工程審核規則（Rules）、技能組（Skills）與三大情境專案導入通用提示詞手冊（Templates），支援軟體、韌體、通訊協定與 RTL 硬體專案。

---

## 二、 核心模組導覽地圖 (Key Modules Map)

| 目錄 / 模組 | 角色與職責 | 關鍵檔案 | 觸發方式 / 指令 |
|---|---|---|---|
| `rules/` | 全域長駐工程治理與 UI 自動分流規範 | `rules/engineering-governance.md`, `rules/30-ui-auto-router.md` | `trigger: always_on`（工程紅線常駐生效；非 UI 任務由 `30-ui-auto-router.md` 自動休眠） |
| `skills/engineering-review-orchestrator/` | 主控審查與調度中樞 | `SKILL.md`, `resources/trace-report-template.md`, `resources/change-plan-template.md` | `/engineering-review-orchestrator` 或自然語言症狀描述 |
| `skills/software-architecture-review/` | 軟體、API、WPF/MVVM、非同步架構審核 | `SKILL.md`, `resources/software-checklist.md` | `/software-architecture-review` 或軟體 Bug/例外關鍵字 |
| `skills/rtl-hardware-review/` | Verilog/VHDL、FPGA、CDC 跨時脈、握手時序審核 | `SKILL.md`, `resources/rtl-checklist.md` | `/rtl-hardware-review` 或硬體/RTL/CDC 關鍵字 |
| `skills/protocol-stack-contract-review/` | 通訊協定、USB/FIFO、Register Map、ACK 語義審核 | `SKILL.md`, `resources/protocol-checklist.md` | `/protocol-stack-contract-review` 或封包/長度/暫存器關鍵字 |
| `skills/change-safety-and-verification/` | 變更安全、Git 優先回滾備份、真實驗證制度 | `SKILL.md`, `resources/verification-template.md` | 改動程式碼（`IMPLEMENT`）或驗證時強制調用 |
| `skills/observed-baseline-and-ssot-sync/` | 實測 100% 仿照優先、可疑先提報與 SSOT 回溯同步 | `SKILL.md`, `resources/baseline-ssot-checklist.md`, `resources/suspicious-behavior-report-template.md` | 涉及 LA/示波器/抓包實測或修正既有規格/Bug 時強制調用 |
| `skills/verification-harness-builder/` | 專案驗證槓桿（Verification Lever）、Feature Map 與錯誤硬化 | `SKILL.md`, `resources/feature-map-template.md`, `resources/verify-skill-template.md`, `resources/guardrail-snippets.md` | 建置專案自動驗證入口、Feature Map 或重複錯誤硬化時調用 |
| `skills/weekly-project-review-and-roadmap/` | 每週專案進度盤點、優化排查與下週規劃 | `SKILL.md`, `resources/weekly-review-template.md`, `resources/automation-prompt-guide.md`, `scripts/collect-weekly-snapshot.ps1`, `scripts/collect-weekly-snapshot.sh` | 詢問本週進度、專案健檢、優化建議或設定 `/automation` 週報時調用 |
| `skills/release-packaging-and-changelog/` | 版本發布門檻、SW↔FW↔RTL 相容追溯、SHA256 打包與 Release Notes/Tag | `SKILL.md`, `resources/release-checklist.md`, `resources/release-notes-template.md`, `resources/release-manifest-example.json`, `scripts/create-release-bundle.ps1`, `scripts/create-release-bundle.sh` | 發布軟體執行檔或 RTL/FPGA 燒錄檔、整理更新功能或建立 Git Tag 時調用 |
| `skills/auto-ui-architect/` | 自動化專業 UI 評估、設計原型匹配與 `DESIGN.md` 一致性對齊 | `SKILL.md`, `references/design-matrix.md` | 由 `30-ui-auto-router.md` 依自然語言自動喚醒分流（Fast-Track / 模式 A / B / C）或 `/auto-ui-architect` |
| `scripts/` | 本倉庫同步安裝與靜態校驗槓桿 | `scripts/sync-config.ps1`, `scripts/sync-config.sh`, `scripts/verify-repo.ps1` | 跨機掛載/V1→V2 升級執行 `sync-config`；改規則後執行 `powershell -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1` |
| `docs/` | 本倉庫行為地圖與技能架構流程詳解 | `docs/Feature_Map.md`, `docs/Architecture_and_Workflow.md` | 查閱本倉庫 `F-01`~`F-10` 驗證對照、整體架構圖與使用流程 |
| `.agents/skills/` | 本倉庫專屬自我驗證技能（Dogfooding） | `.agents/skills/verify-antigravity-ide-auto-setting/SKILL.md` | 本倉庫執行自我驗收與負向測試時調用 |
| `.githooks/` | Git 提交前自動攔截門檻 | `.githooks/pre-commit`, `.gitattributes` | 透過 `git config core.hooksPath .githooks` 啟用自動驗證 |
| `templates/` | 三大情境專案導入通用提示詞手冊 | `templates/project-onboarding-prompts.md` | 複製填入 `XXXX` 貼至 IDE 對話框 |
| `README.md` | 跨電腦掛載、同步更新與手冊導覽說明 | `README.md` | 查閱一鍵掛載指令 |

---

## 三、 全域工程紅線與不可破壞條件 (Protected Invariants)

1. **回覆模式標記（MODE）**：每次回覆開頭必須明確標示 `MODE: TRACE_ONLY | PLAN_ONLY | IMPLEMENT | VERIFY_ONLY`。
2. **TRACE_ONLY 唯讀優先**：遇到原因不明、跨層、協定、硬體時序、併發或高風險問題時，預設先 `TRACE_ONLY`，嚴禁猜測性改碼。
3. **版本回滾（Git 優先，嚴禁重複實體拷貝）**：
   - 凡具備 Git 之專案，一律以 Git 分支（`backup/<Project_Key_Name>_YYYYMMDD_HHMMSS`）或標籤作為回滾點。
   - **全面禁止在硬碟重複建立實體備份資料夾**（僅非 Git 且使用者明確拒絕 Git 時為唯一例外）。
4. **黃金路徑保護**：嚴禁擅自破壞既有功能、公共 API、協定契約或既定黃金路徑。
5. **Change_Log 嚴格 APPEND ONLY**：只能在末尾追加紀錄，嚴禁重排、改寫或刪除歷史。
6. **誠實證據分級**：嚴格區分 `CONFIRMED`（有直接證據）、`INFERRED`（推論及根據）、`UNKNOWN / NOT PROVEN`（未證實）；測試結果非真實執行不得宣稱 `PASS`。
7. **實測原樣仿照優先與 SSOT 回溯同步**：LA／抓包等實測行為必須先 100% 仿照再於外層變通，禁止擅自增刪控制步驟，有疑慮須停在 `PLAN_ONLY` 提報可疑點；中途修正確認後強制回溯掃描並同步或封存早期過時文件與同名複本。
8. **可執行驗證槓桿與重複錯誤硬化**：每個專案須建置可實際執行驗證的槓桿（`.agents/skills/verify-<project>/` 與 `docs/Feature_Map.md`），同類錯誤重複出現時須硬化為編譯／Lint／腳本／測試門檻，禁止僅堆疊文字警告；本倉庫每次修改後強制執行 `powershell -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1`。
