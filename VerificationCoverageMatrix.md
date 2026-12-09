# Verification Coverage Matrix - Antigravity-IDE-Auto-Setting

This matrix records the verification state of rules, skills, templates, and documentation in this repository.
Real execution evidence only: `PASS` | `FAIL` | `BLOCKED` | `NOT RUN`.

| 驗證項目 / 模組 | 驗證層級 | 執行命令 / 驗證方式 | 狀態 | Exit Code | 證據摘要 |
|---|---|---|---|---|---|
| Rule YAML 與常駐字元預算門檻 | Static Lint / Budget Gate | `powershell.exe -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1` | PASS | 0 | `2 rule file(s) valid`（`engineering-governance.md` `always_on` + `30-ui-auto-router.md` `manual`）；常駐總計 `934/1200` 字元 |
| 10 大全域 + 1 在地 Skill 結構 | Schema Check | `powershell.exe -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1` | PASS | 0 | `10 global + 1 local skill(s) match folder names & schema (11 total)`；10 技能均已淨化為顯式／單一意圖觸發 |
| Resource / Reference 範本與跨技能相對路徑引用 | Link Integrity | `powershell.exe -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1` | PASS | 0 | `151 relative reference(s) verified` |
| 全倉庫 Markdown 程式碼圍欄配對 | Markdown Lint | `powershell.exe -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1` | PASS | 0 | `37 markdown file(s) have balanced fences` |
| SSOT 索引同步與 `Change_Log` Append-Only | Governance Gate | `powershell.exe -ExecutionPolicy Bypass -File .\scripts\verify-repo.ps1` | PASS | 0 | `docs/Repo_Index.md` 與 `README.md` 涵蓋全部 2 規則、10+1 技能、文件、範本與腳本；歷史行逐行保留 |
| 跨領域 `.antigravityignore` 與 `apply-project-hygiene.ps1` | Script / PS 5.1 Test | `powershell.exe -ExecutionPolicy Bypass -File .\scripts\apply-project-hygiene.ps1 -ProjectRoot <eDP> -Profiles CSharp -AuditOnly` | PASS | 0 | UTF-8 BOM + `\uXXXX` 跳脫於 PS `5.1.26100.10068` 無 `ArgumentException`，輸出 `(a)~(d)` 報表；`-Apply` 寫入實測維持 `NOT RUN` |
| PowerShell 5.1 AST 語法與 UTF-8 BOM 驗證 | Portability / Encoding | `[System.Management.Automation.Language.Parser]::ParseFile` & BOM Byte Check | PASS | 0 | `verify-repo.ps1`、`apply-project-hygiene.ps1`、`ship-template.ps1` 皆為 `UTF8_BOM=True` 且 `AST_ERRORS=0` |
| 跨機無損掛載與 V1→V2 升級測試 (`sync-config.ps1`) | Integration Test | `scripts/sync-config.ps1`（歷史 Case A/B/C 實測） | PASS | 0 | 實測保留 `mcp_config.json`、`plugins/` 與自建技能；`-TrackedOnly` 通過 |
| 跨平台掛載與 Hook 腳本語法檢驗 (`sh -n`) | Portability Test | `sh -n scripts/sync-config.sh`（Git Bash `C:\Program Files\Git\bin\sh.exe`） | PASS | 0 | `SH_SYNC_RC=0`（原生 Linux/macOS 實體機執行維持 `NOT RUN`） |
