# Repo_Index.md - Antigravity-IDE-Auto-Setting 專案記憶索引

本檔案為 `Antigravity-IDE-Auto-Setting`（Antigravity 全域工程審核規則與技能庫）的專案記憶與架構導覽地圖。維護本倉庫時請先讀取本文件作為事實基準，勿盲目全盤掃描。

---

## 一、 專案核心基本資料
- **專案名稱**：`Antigravity-IDE-Auto-Setting`
- **本地掛載路徑**：`~/.gemini/config`（Windows: `%USERPROFILE%\.gemini\config`）
- **GitHub 私人倉庫**：`https://github.com/sung1102/Antigravity-IDE-Auto-Setting.git`
- **核心職責**：存放 Antigravity IDE 的精簡全域工程規則（`rules/`，採 Lite / Strict 雙模式）、10 個按需載入技能組（`skills/`）與專案導入／本地收尾範本（`templates/`）。

---

## 二、 核心模組導覽地圖 (Key Modules Map)

| 目錄 / 模組 | 角色與職責 | 關鍵檔案 | 觸發方式 / 指令 |
|---|---|---|---|
| `rules/` | 全域工程治理（Lite/Strict 雙模式）與手動 UI 路由 | `rules/engineering-governance.md`（`trigger: always_on`）、`rules/30-ui-auto-router.md`（`trigger: manual`） | 預設 Lite 快車道；`[STRICT]` 顯式觸發完整審查 |
| `skills/engineering-review-orchestrator/` | 主控審查與調度中樞 | `SKILL.md`, `resources/trace-report-template.md`, `resources/change-plan-template.md` | `[STRICT]`、`/engineering-review-orchestrator` 或白話要求嚴格／深度審查 |
| `skills/software-architecture-review/` | 軟體、API、WPF/MVVM、非同步架構審核 | `SKILL.md`, `resources/software-checklist.md` | `[STRICT]`、`/software-architecture-review` 或明確要求架構審查 |
| `skills/rtl-hardware-review/` | Verilog/VHDL、FPGA、CDC 跨時脈、握手時序審核 | `SKILL.md`, `resources/rtl-checklist.md` | `[STRICT]`、`/rtl-hardware-review` 或明確要求 RTL/時序審查 |
| `skills/protocol-stack-contract-review/` | 通訊協定、USB/FIFO、Register Map、ACK 語義審核 | `SKILL.md`, `resources/protocol-checklist.md` | `[STRICT]`、`/protocol-stack-contract-review` 或明確要求協定對齊檢查 |
| `skills/change-safety-and-verification/` | 變更安全、Git 優先回滾、Append-Only 與驗證報告 | `SKILL.md`, `resources/verification-template.md` | `[STRICT]` 或 `/change-safety-and-verification` 時執行完整流程 |
| `skills/observed-baseline-and-ssot-sync/` | 實測 100% 仿照優先、可疑先提報與 SSOT 回溯同步 | `SKILL.md`, `resources/baseline-ssot-checklist.md`, `resources/suspicious-behavior-report-template.md` | `[STRICT]`、`/observed-baseline-and-ssot-sync` 或實測基準／SSOT 審查 |
| `skills/verification-harness-builder/` | 專案驗證槓桿（Verification Lever）、Feature Map 與錯誤硬化 | `SKILL.md`, `resources/feature-map-template.md`, `resources/verify-skill-template.md`, `resources/guardrail-snippets.md` | 明確要求建置驗證框架／Feature Map 或 `/verification-harness-builder` |
| `skills/weekly-project-review-and-roadmap/` | 每週專案進度盤點、優化排查與下週規劃 | `SKILL.md`, `resources/weekly-review-template.md`, `resources/automation-prompt-guide.md`, `scripts/collect-weekly-snapshot.ps1`, `scripts/collect-weekly-snapshot.sh` | 明確要求盤點本週進度／下週規劃或 `/weekly-project-review-and-roadmap` |
| `skills/release-packaging-and-changelog/` | 版本發布門檻、SW↔FW↔RTL 相容追溯、SHA256 打包與 Release Notes/Tag | `SKILL.md`, `resources/release-checklist.md`, `resources/release-notes-template.md`, `resources/release-manifest-example.json`, `scripts/create-release-bundle.ps1`, `scripts/create-release-bundle.sh` | 明確要求發版打包／整理 Release Notes 或 `/release-packaging-and-changelog` |
| `skills/auto-ui-architect/` | 專業 UI 評估、設計原型匹配與 `DESIGN.md` 一致性對齊 | `SKILL.md`, `references/design-matrix.md` | 明確要求 UI 美化翻新／跨頁視覺定調或 `/auto-ui-architect` |
| `scripts/` | 本倉庫同步安裝、跨專案防耗能體檢與靜態校驗槓桿 | `scripts/sync-config.ps1`, `scripts/sync-config.sh`, `scripts/verify-repo.ps1`, `scripts/apply-project-hygiene.ps1` | 跨機掛載執行 `sync-config`；新／舊專案體檢或初始化執行 `apply-project-hygiene.ps1`；改規則後執行 `verify-repo.ps1` |
| `docs/` | 本倉庫索引、行為地圖與技能架構流程詳解 | `docs/Repo_Index.md`, `docs/Feature_Map.md`, `docs/Architecture_and_Workflow.md` | 查閱本倉庫 `F-01`~`F-10` 驗證對照、整體架構與使用流程 |
| `.agents/skills/` | 本倉庫專屬自我驗證技能（Dogfooding） | `.agents/skills/verify-antigravity-ide-auto-setting/SKILL.md` | 本倉庫執行自我驗收與負向測試時調用 |
| `.githooks/` | Git 提交前自動攔截門檻 | `.githooks/pre-commit`, `.gitattributes` | 透過 `git config core.hooksPath .githooks` 啟用自動驗證 |
| `templates/` | 專案導入提示詞、雙層記憶範本、跨領域 `.antigravityignore` 範本庫與本地一鍵收尾範本 | `templates/project-onboarding-prompts.md`, `templates/GEMINI-slim-template.md`, `templates/Project_Index-template.md`, `templates/ship-template.ps1`, `templates/ignore/common.antigravityignore`, `templates/ignore/csharp.antigravityignore`, `templates/ignore/bcb.antigravityignore`, `templates/ignore/cpp.antigravityignore`, `templates/ignore/rust.antigravityignore`, `templates/ignore/firmware.antigravityignore`, `templates/ignore/rtl.antigravityignore` | 導入雙層記憶、多語言混合架構（如 `C# + Rust`）、產生 `.antigravityignore` 或複製／升級本地 `ship.ps1` |
| `README.md` | 跨電腦掛載、同步更新與手冊導覽說明 | `README.md` | 查閱一鍵掛載指令 |

---

## 三、 全域工程紅線與不可破壞條件 (Protected Invariants)

1. **Lite 預設快車道＋`[STRICT]` 顯式閘道**：預設僅做最小改動，不主動載入大型 `SKILL.md`、不代跑 Git 收尾或長腳本；僅於使用者明確輸入 `[STRICT]`、`/skill` 或要求嚴格／深度審查時展開完整流程。
2. **不確定先唯讀查證**：遇到原因不明或風險過高問題，先查證不猜改；Lite 下若風險過高，僅用 1 行詢問是否切換 `[STRICT]`。
3. **版本回滾（Git 優先，嚴禁重複實體拷貝）**：具備 Git 之專案一律以 Git 分支（`backup/<Project_Key_Name>_YYYYMMDD_HHMMSS`）或標籤作為回滾點，嚴禁在硬碟重複複製實體備份資料夾。
4. **黃金路徑保護**：嚴禁擅自破壞既有功能、公共 API、協定契約或既定黃金路徑。
5. **`Change_Log.md` 嚴格 APPEND ONLY**：只能在末尾追加紀錄，嚴禁重排、改寫或刪除歷史。
6. **誠實證據分級**：未實際執行的測試不得宣稱 `PASS`，區分已確認事實與推論。
7. **本倉驗證門檻**：修改本倉庫規則／技能後，執行 `powershell -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1` 確認 7/7 通過。
