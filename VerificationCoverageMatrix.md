# Verification Coverage Matrix - Antigravity-IDE-Auto-Setting

This matrix records the verification state of rules, skills, templates, and documentation in this repository.
Real execution evidence only: `PASS` | `FAIL` | `BLOCKED` | `NOT RUN`.

| 驗證項目 / 模組 | 驗證層級 | 執行命令 / 驗證方式 | 狀態 | Exit Code | 證據摘要 |
|---|---|---|---|---|---|
| Rule YAML 語法檢驗 | Static Lint | `powershell -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1` | PASS | 0 | `2 rule file(s) valid`（`engineering-governance.md` + `30-ui-auto-router.md`，均含 `trigger: always_on`） |
| 10 大全域 + 1 在地 Skill 結構 | Schema Check | `powershell -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1` | PASS | 0 | `10 global + 1 local skill(s) match folder names & schema (11 total)`（含多行 YAML 與 `auto-ui-architect`） |
| Resource / Reference 範本與跨技能相對路徑引用 | Link Integrity | `powershell -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1` | PASS | 0 | `128 relative reference(s) verified`（含 `skills/auto-ui-architect/references/design-matrix.md`） |
| 全倉庫 Markdown 程式碼圍欄配對 | Markdown Lint | `powershell -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1` | PASS | 0 | `36 markdown file(s) have balanced fences`（含 UI 設計矩陣與 `DESIGN.md` 範本） |
| SSOT 索引同步與 Change_Log Append-Only | Governance Gate | `powershell -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1` | PASS | 0 | `GEMINI.md`/`README.md` 涵蓋全部 2 規則、10+1 技能、文件、`.gitattributes`、`pre-commit` 與 `sync-config`；163 行歷史保留（共 172 行） |
| 自我套用資產與 README 漂移攔截 | Dogfooding Gate | `powershell -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1` | PASS | 0 | `Feature_Map.md`、`Architecture_and_Workflow.md`、`.gitattributes`、`sync-config`、`.agents/skills/verify-*`、`.githooks/pre-commit` 均存在且無漂移 |
| CP950/Big5 主控台與負向護欄夾具驗證 | Encoding / Negative Gate | 強制 `CP950` 實跑 `verify-repo.ps1` & 毀損夾具負向測試（`-SkipGitAppendCheck`） | PASS | 0 | `NEG_GUARDRAIL_RC=1` 精準攔截缺 `trigger`、錯名、空多行 `description: >`、斷鏈、未閉合圍欄與缺規則索引 |
| 跨機無損掛載與 V1→V2 升級測試 | Integration Test | `scripts/sync-config.ps1`（Case A/B/C1/C2 夾具實測） | PASS | 0 | 實測保留 `mcp_config.json`、`plugins/` 與自建技能；碰撞與修改檔先備份不硬蓋；`-TrackedOnly` 通過 |
| 週期唯讀快照腳本實測 (`.ps1` / `.sh`) | Script Test | 強制 `CP950` 跑 `collect-weekly-snapshot.ps1` & `sh -n` 驗 `.sh` | PASS | 0 | 快照輸出近 7 天提交、缺口與技術債（`SNAP_CP950_RC=0`）；`.sh` 語法檢驗通過 |
| 發布打包腳本實測與負向門檻驗證 (`.ps1` / `.sh`) | Script / JSON / Security Gate | 強制 `CP950` 跑 `create-release-bundle.ps1`、`sh -n` + Git Bash 實跑 `.sh`、`ConvertFrom-Json` | PASS | 0 | `DIRTY_GATE_RC=2` 阻斷未提交工作區；`PS_CP950_RC=0` / `PS_MULTI_ARG_RC=0` / `SH_SYNTAX_RC=0` / `SH_RUN_RC=0`；SHA256 核對、中文 Commit 與 `release-manifest-example.json` 全部通過 |
| 基準提交與工作區同步確認 (`37707f4`) | VCS Sync | `git rev-parse --short HEAD` & `git status -sb` | PASS | 0 | 本輪以 `37707f4`（對齊 `origin/main`）為基準開立備份分支 `backup/Antigravity-IDE-Auto-Setting_20261202_144826` |
| 本次 UI 技能整合 Pre-Commit、遞迴同步與推送 | VCS / Hook Gate | `git commit`（觸發 `.githooks/pre-commit`）、`sync-config.ps1` & `git push` | NOT RUN | - | 待本次變更 commit 時實測 Hook 攔截、`sync-config.ps1` 遞迴同步至 `~/.gemini/config` 與遠端推送，於結案回覆回報真實 Exit Code |
| 跨平台掛載腳本驗證 (PowerShell) | Integration Test | PowerShell 命令測試 `backup_$ts` 與 `git clone` 語法 | PASS | 0 | Windows PowerShell 腳本語法檢驗通過 |
| 跨平台掛載與 Hook 腳本語法檢驗 (`sh -n`) | Portability Test | `sh -n scripts/sync-config.sh` & `.githooks/pre-commit` | PASS | 0 | `SH_SYNC_RC=0`、`SH_HOOK_RC=0`；原生 Linux/macOS 實體機執行維持 `NOT RUN` |
