# Feature & Verification Map - Antigravity-IDE-Auto-Setting
> 本文件為 `Antigravity-IDE-Auto-Setting` 自我套用 `verification-harness-builder` 規範之行為級功能與驗證地圖。
> 若與本倉庫實際檔案（Tier 1）衝突，以實碼與實跑結果為準，並嚴格區分 **Doc Drift** 與 **Product Bug**。

## 1. 專案驗證快速入口 (Quick Verification Entry)
- **專案關鍵名稱 (Project Key Name)**：`Antigravity-IDE-Auto-Setting`
- **一鍵自動化驗證槓桿 (Verify Lever)**：`powershell -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1`
- **專案專屬驗證技能**：`.agents/skills/verify-antigravity-ide-auto-setting/SKILL.md`
- **Git 提交自動攔截門檻**：`.githooks/pre-commit`（透過 `git config core.hooksPath .githooks` 啟用，並由 `.gitattributes` 鎖定 LF 行尾）
- **外部環境依賴**：Windows PowerShell 5.1+ / PowerShell 7+（Linux/macOS Bash 掛載檢查與需互動憑證之 GitHub 推送除外）。

---

## 2. 功能行為與驗證對照表 (Feature Map)

| Feature ID | 功能名稱 | 觸發入口 (檔案 / 規則 / 腳本) | 驗證槓桿與操作步驟 (How to Drive) | 預期可觀察硬證據 (Expected Proof) | 已知地雷 / 保護契約 (Pitfalls & Invariants) |
|---|---|---|---|---|---|
| `F-01` | 全域 Lite/Strict 雙模式工程治理與手動 UI 路由 | `rules/engineering-governance.md`、`rules/30-ui-auto-router.md`、`GEMINI.md` | 執行 `verify-repo.ps1` Check 1 & Check 7 (`always_on <= 1200` 字元) | `[PASS] Rules Frontmatter` 與常駐字元上限門檻（Lite 預設、Strict 顯式、`30-ui-auto-router.md` 為 `manual`） | 常駐規則總字元不得突破 `1200` 字元；Lite 模式不得自動展開大型流程或代跑 Git 收尾 |
| `F-02` | 10 大工程技能（高門檻單一意圖觸發） | `skills/*/SKILL.md` 及 `resources/*.md` / `references/*.md` | 執行 `verify-repo.ps1` Check 2 & 3 (`Skills Schema` / `Link Integrity`) | 所有技能資料夾名與 frontmatter `name` 一致，且所有相對路徑存在 | 僅在 `[STRICT]`、`/skill` 或明確專項任務時觸發；不可變更既有技能 `name` 而不更新 `docs/Repo_Index.md`/`README.md` |
| `F-03` | 專案導入手冊、雙層記憶通用範本、Ignore 庫與收尾腳本 | `templates/project-onboarding-prompts.md`、`templates/GEMINI-slim-template.md`、`templates/Project_Index-template.md`、`templates/ship-template.ps1`、`templates/ignore/common.antigravityignore`、`templates/ignore/csharp.antigravityignore`、`templates/ignore/bcb.antigravityignore`、`templates/ignore/cpp.antigravityignore`、`templates/ignore/rust.antigravityignore`、`templates/ignore/firmware.antigravityignore`、`templates/ignore/rtl.antigravityignore` | 執行 `verify-repo.ps1` Check 4、Check 5 & Check 7 | 圍欄成對平衡；雙層記憶範本、7 類 ignore、`ship-template.ps1` 與 `README.md` 索引同步 | 保留 `XXXX` 佔位符與雙層記憶規範（專案 `GEMINI.md <= 1200` 字元）；專案驗證門檻須跨機自包含 |
| `F-04` | 倉庫靜態校驗槓桿與負向攔截 | `scripts/verify-repo.ps1` | 正向跑本倉；負向以 `-SkipGitAppendCheck` 跑毀損夾具 | 正向 Exit Code `0`；負向偵測錯名/斷鏈/圍欄失衡/漂移並回傳 Exit Code `1` | 必須相容 Windows PowerShell 5.1（勿依賴 PS 7 專用運算子如 `&&`） |
| `F-05` | 自我驗證技能與 `pre-commit` 門檻 | `.agents/skills/verify-antigravity-ide-auto-setting/SKILL.md`、`.githooks/pre-commit` | 執行 `git config --get core.hooksPath` 與真實 `git commit` 觸發 Hook | `core.hooksPath` 為 `.githooks`，且 `git commit` 自動印出 `[pre-commit]` 與 `PASS` | 新環境 `git clone` 不會自動啟用 `.githooks`，須按 `README.md` 執行一次 `git config` |
| `F-06` | Append-Only 歷史與 SSOT 索引不變量 | `Change_Log.md`、`docs/Repo_Index.md`、`README.md`、`VerificationCoverageMatrix.md`、`docs/Architecture_and_Workflow.md` | 執行 `verify-repo.ps1` Check 5 & 6 (`SSOT Index Sync` / `Change_Log Append-Only`) | 所有歷史行與 `HEAD:Change_Log.md` 逐行一致，所有技能與資產皆有索引 | `Change_Log.md` 嚴禁修改或重排歷史條目；`GEMINI.md` 僅保留精簡個人偏好，不放倉庫大索引 |
| `F-07` | 跨電腦無損掛載與 V1→V2 升級工具 | `scripts/sync-config.ps1`、`scripts/sync-config.sh`、`verify-repo.ps1 -TrackedOnly` | 測試全新安裝、無 `.git` 原位接管、有 `.git` V1→V2 升級並保留自建技能與 `mcp_config.json` | Exit Code `0`；自建技能與 MCP 原封保留，撞名或修改檔先備份不硬蓋 | 嚴禁動到未追蹤的自建技能資料夾；dirty 追蹤檔未帶 `-BackupOnLocalModify` 須安全中止 |
| `F-08` | 週期進度盤點、快照腳本與週報規劃技能 | `skills/weekly-project-review-and-roadmap/SKILL.md`、`collect-weekly-snapshot.ps1`/`.sh` | 執行唯讀快照腳本蒐證並比對 `Change_Log.md` / `VerificationCoverageMatrix.md` / `Feature_Map.md` | 唯讀輸出週報與下週排程，未改動任何產品碼且 CP950 中文正常解碼 | 週報排查嚴守唯讀；`/automation` 排程須先試跑授權唯讀命令白名單 |
| `F-09` | 發布打包、SHA256 校驗與 SW↔FW↔RTL 追溯技能 | `skills/release-packaging-and-changelog/SKILL.md`、`create-release-bundle.ps1`/`.sh` | 執行 `create-release-bundle`（含 Clean Gate 負向測試與正常打包實測）及 `verify-repo.ps1` | Dirty Worktree 遭阻斷；正常建置產出 `SHA256SUMS.txt`、`release-manifest.json` 與草稿且 CP950 正常 | 大型二進位產物不入 Git 分支；未實體上板不可去 `-rc` 或宣稱 GA |
| `F-10` | UI 評估與風格對齊技能（手動觸發） | `rules/30-ui-auto-router.md`、`skills/auto-ui-architect/SKILL.md`、`skills/auto-ui-architect/references/design-matrix.md` | 執行 `verify-repo.ps1`（Rules Frontmatter / Skills Schema / Link Integrity / SSOT Sync） | `30-ui-auto-router.md` 為 `trigger: manual`；`skills/auto-ui-architect/references/design-matrix.md` 連結存在 | 僅於明確要求美化翻新或 `/auto-ui-architect` 時單獨觸發；純邏輯/XAML 綁定嚴禁誤觸 |
| `F-11` | 跨專案防耗能衛生體檢與初始化工具 | `scripts/apply-project-hygiene.ps1`、`templates/ignore/common.antigravityignore` | 執行 `apply-project-hygiene.ps1 -ProjectRoot <proj> -Profiles <...> -AuditOnly`（加 `-Apply` / `-UpdateShip` 才寫檔） | 輸出 `(a)~(e)` 報表（`GEMINI.md <= 1200`、`.antigravityignore` 覆蓋、技能掃描、規則字元、`ship.ps1` 新舊檢查） | 預設唯讀不寫入目標專案；支援 `CSharp,BCB,CPP,Rust,Firmware,RTL` 多選組合；`ship.ps1` 需明確 `-UpdateShip` 才覆蓋 |

---

## 3. 漂移巡檢紀錄 (Drift Audit Status)
- **最後與 Tier 1 實碼核對日期**：`2026-12-09`
- **上次巡檢發現**：`新增通用雙層記憶範本 templates/GEMINI-slim-template.md 與 templates/Project_Index-template.md，升級 project-onboarding-prompts.md 情境 3 為跨應用通用升級範本（含 Profile 對照表、Git 與非 Git 舊專案流程及完整 git add 清單），並納入 verify-repo.ps1 與 SSOT 文件同步`
