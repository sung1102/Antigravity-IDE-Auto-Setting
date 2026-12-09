# Change Log - Antigravity-IDE-Auto-Setting

All notable changes to the Antigravity Global Engineering Review Rules and Skills repository will be documented in this file.
This file is strictly **APPEND ONLY**. Never reorder, delete, or rewrite historical entries.

---

## [2026-10-21] Initial Release - Global Engineering Review Rules & Skills
- **Type**: Initial Setup
- **Base Commit**: `0f8f902`
- **Details**:
  - Initialized global engineering governance rule (`rules/engineering-governance.md`).
  - Implemented 5 engineering review skills: `engineering-review-orchestrator`, `software-architecture-review`, `rtl-hardware-review`, `protocol-stack-contract-review`, and `change-safety-and-verification`.
  - Added template checklists and report templates in `skills/*/resources/`.
  - Added cross-machine setup guide in `README.md`.
  - Bound and pushed repository to `https://github.com/sung1102/Antigravity-IDE-Auto-Setting.git`.

---

## [2026-10-21] Add Generic Project Onboarding Prompts Manual
- **Type**: Feature
- **Base Commit**: `d2c70d1`
- **Details**:
  - Added `templates/project-onboarding-prompts.md` containing generic prompt templates for Scenarios 1 (Brand-New), 2 (Legacy Onboarding), and 3 (Governance Upgrade).
  - Updated `README.md` to index the `templates/` directory and usage guide.

---

## [2026-10-21] Enforce Git-Only Backup Policy (Eliminate Physical Duplication)
- **Type**: Bugfix / Policy Alignment
- **Base Commit**: `6743b46`
- **Details**:
  - Updated `engineering-governance.md` Rule 3 to strictly enforce Git branch/tag backups and eliminate physical folder copies when Git is available.
  - Refactored `change-safety-and-verification/SKILL.md` to establish Git-only rollback procedures.
  - Updated `project-onboarding-prompts.md` Scenario 2 to use Git Baseline instead of local physical folder copies.
  - Updated `README.md` to declare the Git-only backup policy.

---

## [2026-10-21] Explicitly Include Change_Log.md in Legacy Onboarding Workflow
- **Type**: Bugfix / Template Enhancement
- **Base Commit**: `f0026e7`
- **Details**:
  - Updated `project-onboarding-prompts.md` Scenario 2 steps 4 and 5 to explicitly mandate creating or appending to `Change_Log.md` and generating `VerificationCoverageMatrix.md`.

---

## [2026-10-21] Align Repository with Project Governance Baseline (Scenario 3 Upgrade)
- **Type**: Governance Alignment
- **Base Commit**: `f0026e7`
- **Details**:
  - Created safety backup tag `backup/pre-governance-upgrade-20261021153717`.
  - Added `GEMINI.md` project memory index to anchor architectural navigation and governance rules.
  - Added `Change_Log.md` complying strictly with APPEND-ONLY rules.
  - Added `VerificationCoverageMatrix.md` tracking repository validation and linting items.
  - Verified 1-to-1 repository name mapping: `Antigravity-IDE-Auto-Setting`.


---

## [2026-11-25] Add Observed Baseline Replication & SSOT Retroactive Sync Skill
- **Type**: Feature / Governance Enhancement
- **Base Commit**: `48ea74d`
- **Details**:
  - Added new global skill `skills/observed-baseline-and-ssot-sync/SKILL.md` with `resources/baseline-ssot-checklist.md` and `resources/suspicious-behavior-report-template.md`.
  - Enforced Replicate-First discipline for LA/oscilloscope/packet captures: replicate observed behavior 100% before outer-layer adaptation; prohibit unauthorized addition/removal of control steps; mandate `PLAN_ONLY` suspicious-behavior reporting before altering observed sequences.
  - Enforced Truth Priority Hierarchy (Tier 1 > Tier 2 > Tier 3) and mandatory Retroactive Sweep on confirmation to update or deprecate stale docs, configs, and duplicate snapshots.
  - Integrated references into `rules/engineering-governance.md`, `engineering-review-orchestrator`, `protocol-stack-contract-review`, `change-safety-and-verification`, `templates/project-onboarding-prompts.md`, `GEMINI.md`, and `README.md`.


---

## [2026-11-25] Add Repo Self-Verification Lever & Verification Harness Builder Skill
- **Type**: Feature / Verification & Guardrail Enhancement
- **Base Commit**: `b5f2db6`
- **Details**:
  - Synced workspace and GitVault mirror from `48ea74d` to `b5f2db6` (`observed-baseline-and-ssot-sync`) and created backup branch `backup/Antigravity-IDE-Auto-Setting_20261125_165735`.
  - Added deterministic self-verification script `scripts/verify-repo.ps1` checking rules frontmatter, skill directory/name alignment, relative resource links, markdown code fence pairing, `GEMINI.md`/`README.md` index synchronization, and `Change_Log.md` Append-Only integrity.
  - Added global skill `skills/verification-harness-builder/SKILL.md` with `resources/feature-map-template.md` and `resources/verify-skill-template.md` to establish project-level executable verification levers, behavior-level Feature Maps, Doc Drift vs Product Bug triage, and Prose-to-Guardrail error escalation.
  - Integrated references into `rules/engineering-governance.md`, `skills/engineering-review-orchestrator/SKILL.md`, `skills/change-safety-and-verification/SKILL.md`, `templates/project-onboarding-prompts.md`, `GEMINI.md`, and `README.md`.


---

## [2026-11-25] Enhance Orchestrator Collaboration, Change Hygiene, and Guardrail Snippets (Option B)
- **Type**: Enhancement / Process & Verification Hardening
- **Base Commit**: `d1cf786`
- **Details**:
  - Created Git safety backup branch `backup/Antigravity-IDE-Auto-Setting_20261125_183252`.
  - Upgraded `skills/engineering-review-orchestrator/SKILL.md` and `resources/change-plan-template.md` with Phase 1/3 Sharpen & In-Your-Own-Words alignment, Phase 2 parallel read-only `research` subagent tracing, and Phase 5 `browser` verification + Blind Verification guidance.
  - Upgraded `skills/change-safety-and-verification/SKILL.md` and `resources/verification-template.md` with Minimal Clean Diff & Unslop discipline, explicit separation of `Regression` vs `New Behavior Proof`, and `Guardrail Escalation` tracking.
  - Added `skills/verification-harness-builder/resources/guardrail-snippets.md` providing deterministic templates for Git `pre-commit`, C#/WPF (`Directory.Build.props`, `.editorconfig`), RTL (`verilator`, `iverilog`/`vvp`), and Python (`ruff`, `pytest`), and indexed it in `SKILL.md`, `GEMINI.md`, and `README.md`.


---

## [2026-11-25] Self-Dogfooding Alignment, README Drift Fix & Pre-Commit Gate
- **Type**: Dogfooding / SSOT Alignment & Guardrail Hardening
- **Base Commit**: `8f53ec7`
- **Details**:
  - Created Git safety backup branch `backup/Antigravity-IDE-Auto-Setting_20261125_184026`.
  - Applied `verification-harness-builder` to this repository itself by adding `docs/Feature_Map.md`, `.agents/skills/verify-Antigravity-IDE-Auto-Setting/SKILL.md`, and `.githooks/pre-commit`.
  - Fixed SSOT Doc Drift in `README.md` (updated Scenario 1–3 summary table from stale `01~03` to `01~04` + `Feature_Map.md` + `.agents/skills/verify-*`, updated directory tree, and documented `git config core.hooksPath .githooks`).
  - Upgraded `scripts/verify-repo.ps1` (7 checks) to validate `.agents/skills/*/SKILL.md` schema, self-dogfooding asset presence, SSOT index coverage, and block stale `01~03` drift in `README.md`.
  - Updated `GEMINI.md` Key Modules Map and `VerificationCoverageMatrix.md`.


---

## [2026-11-26] Full Repo Optimization (Report B P0-P2) & Architecture Workflow Guide
- **Type**: Optimization / Documentation & Guardrail Hardening
- **Base Commit**: `e8eb91e`
- **Details**:
  - Created Git safety backup branch `backup/Antigravity-IDE-Auto-Setting_20261126_100318`.
  - Added `.gitattributes` to enforce LF on `.sh`/`.githooks/*` and CRLF on `.ps1`/`.md`/`.json`/`.xml`/`.props`, eliminating cross-platform line-ending warnings.
  - Updated `templates/project-onboarding-prompts.md` and `skills/change-safety-and-verification/SKILL.md` with dual Windows PowerShell and Bash backup commands.
  - Added Antigravity native `.agents/hooks.json` lifecycle guardrail snippet to `skills/verification-harness-builder/resources/guardrail-snippets.md`.
  - Closed the guardrail loop across `software-architecture-review` (also fixed `INotifyPropertyChanged` typo), `rtl-hardware-review`, and `protocol-stack-contract-review`.
  - Added `docs/Architecture_and_Workflow.md` and README Section 2 overview diagram detailing the layered architecture, `MODE` transitions, Phases 1–5 closed loop, all 7+1 skills, and delta onboarding paths.
  - Standardized local verify skill name to lowercase-hyphenated `.agents/skills/verify-antigravity-ide-auto-setting/SKILL.md`, made `GEMINI.md` path portable (`%USERPROFILE%\.gemini\config`), and upgraded `scripts/verify-repo.ps1` to validate lowercase skill names, `docs/*.md` links, `.gitattributes`, and `Architecture_and_Workflow.md`.


---

## [2026-11-26] Add Non-Destructive Cross-PC Mount & V1-to-V2 Sync Tool
- **Type**: Feature / Cross-Machine Deployment & Custom-Skill Protection
- **Base Commit**: `40cb48c`
- **Details**:
  - Created Git safety backup branch `backup/Antigravity-IDE-Auto-Setting_20261126_103142`.
  - Added `scripts/sync-config.ps1` and `scripts/sync-config.sh` handling fresh installs, non-destructive in-place mounts (preserving `mcp_config.json`, `plugins/`, `projects/`, and user-built custom skills), and safe V1-to-V2 Git fast-forward upgrades (guarding local tracked edits with `-BackupOnLocalModify`).
  - Added `-TrackedOnly` switch to `scripts/verify-repo.ps1` so target machines with personal untracked skills pass verification cleanly, and added `sync-config.ps1`/`.sh` to SSOT index & Dogfooding checks.
  - Updated `README.md`, `GEMINI.md`, `docs/Feature_Map.md`, `docs/Architecture_and_Workflow.md`, and `templates/project-onboarding-prompts.md` (with Step 0 global-brain version pre-flight).


---

## [2026-11-26] Fix CP950/Big5 PowerShell UTF-8 Decoding Mismatch in Verify & Sync Scripts
- **Type**: Bugfix / Windows Codepage Encoding Hardening
- **Base Commit**: `6f95631`
- **Details**:
  - Created Git safety backup branch `backup/Antigravity-IDE-Auto-Setting_20261126_111432`.
  - Fixed false-positive failure in `scripts/verify-repo.ps1` Check 6 (`Historical line 103 modified`) triggered on Taiwanese Windows PowerShell (`CP950`/`Big5`) where `git show HEAD:Change_Log.md` UTF-8 output (containing `U+2013` en-dash on line 103) was decoded as CP950.
  - Added `Invoke-GitUtf8Text` (`System.Diagnostics.Process` with `StandardOutputEncoding = UTF8`) in `scripts/verify-repo.ps1` and set UTF-8 console/pipeline encoding guards in both `scripts/verify-repo.ps1` and `scripts/sync-config.ps1`.


---

## [2026-11-26] Add Weekly Project Review & Roadmap Skill, Snapshot Scripts & Automation Guide
- **Type**: Feature / Weekly Audit, Planning & Automation Enablement
- **Base Commit**: `2c4afa3`
- **Details**:
  - Created Git safety backup branch `backup/Antigravity-IDE-Auto-Setting_20261126_114851`.
  - Added 8th global skill `skills/weekly-project-review-and-roadmap/SKILL.md` with `resources/weekly-review-template.md` and `resources/automation-prompt-guide.md` (`/automation` cron setup & self-contained run prompt).
  - Added read-only cross-platform snapshot collectors `skills/weekly-project-review-and-roadmap/scripts/collect-weekly-snapshot.ps1` (CP950-safe UTF-8) and `collect-weekly-snapshot.sh` scanning recent commits, `backup/*` branches, `Change_Log.md`, `VerificationCoverageMatrix.md` open items, `Feature_Map.md` drift audit, `TODO/FIXME/HACK/DEPRECATED` markers, and verification levers.
  - Updated `scripts/verify-repo.ps1` Check 3 to resolve skill-local `scripts/` paths properly, and synced `engineering-review-orchestrator/SKILL.md`, `GEMINI.md`, `README.md` (added Section 7 weekly usage guide), `docs/Architecture_and_Workflow.md` (added Section 6), `docs/Feature_Map.md` (`F-08`), and `VerificationCoverageMatrix.md`.

## [2026-11-26] Add Release Packaging, Artifact Traceability & Changelog Skill
- **Base Commit**: `5ecdf22`
- **Details**:
  - Created Git safety backup branch `backup/Antigravity-IDE-Auto-Setting_20261126_143827`.
  - Added 9th global skill `skills/release-packaging-and-changelog/SKILL.md` with `resources/release-checklist.md`, `resources/release-notes-template.md`, and `resources/release-manifest-example.json` covering SW/FW/RTL release gating, STA (`WNS >= 0`, `TNS == 0`) checks, SW↔FW↔RTL compatibility & embedded fingerprint traceability, binary `.gitignore` isolation, `-rc.N` honest downgrade when board testing is `NOT RUN`, and Annotated Git Tag / GitHub Release workflow.
  - Added cross-platform release bundle builders `skills/release-packaging-and-changelog/scripts/create-release-bundle.ps1` (Windows PowerShell 5.1+, CP950-safe UTF-8) and `create-release-bundle.sh` (POSIX sh) enforcing Clean Worktree Release Gate, SHA-256 checksums (`SHA256SUMS.txt`), `release-manifest.json`, and `Release_Notes_DRAFT.md`.
  - Synced `skills/engineering-review-orchestrator/SKILL.md`, `GEMINI.md`, `README.md` (added Section 8 release guide), `docs/Architecture_and_Workflow.md` (added Section 7 and `Layer 2F`), `docs/Feature_Map.md` (`F-09`), and `VerificationCoverageMatrix.md`.

## [2026-12-02] Integrate Auto UI Router Rule & Auto UI Architect Skill
- **Base Commit**: `37707f4`
- **Details**:
  - Created Git safety backup branch `backup/Antigravity-IDE-Auto-Setting_20261202_144826`.
  - Audited existing rules and skills for UI styling conflicts (`rules/engineering-governance.md` and `skills/software-architecture-review/SKILL.md` address logic/MVVM/thread safety only with zero visual token conflicts) and added explicit visual-vs-logic separation pointers.
  - Added global router rule `rules/30-ui-auto-router.md` (`trigger: always_on` + natural-language Fast-Track / Mode A / B / C / Sleep routing) and 10th global skill `skills/auto-ui-architect/SKILL.md` with `references/design-matrix.md` (function-to-UI prototypes, 100-point audit rubric, and `DESIGN.md` SSOT template).
  - Enhanced `scripts/verify-repo.ps1` (multiline YAML scalar frontmatter parsing, Check 3 `references/` relative path verification, and Check 5 `rules/*.md` index enforcement) and `scripts/sync-config.sh` (fallback check covering `30-ui-auto-router.md` and recursive `skills/auto-ui-architect/references/design-matrix.md`).
  - Synced `skills/engineering-review-orchestrator/SKILL.md`, `skills/software-architecture-review/SKILL.md`, `GEMINI.md`, `README.md` (added Section 9), `docs/Architecture_and_Workflow.md` (added `Layer 2G` & Section 8), `docs/Feature_Map.md` (`F-10`), and `VerificationCoverageMatrix.md`.

## [2026-12-09] Token Diet & High-Threshold Single-Intent Trigger Refactor (Modified Plan A)
- **Base Commit**: `bd5cc76`
- **Details**:
  - Created Git safety backup branch `backup/Antigravity-IDE-Auto-Setting_20261209_133703`.
  - Moved `Antigravity-IDE-Auto-Setting` repository index out of global `GEMINI.md` into `docs/Repo_Index.md`, slimming `GEMINI.md` to minimal user preferences plus a single pointer for self-maintenance.
  - Switched `rules/30-ui-auto-router.md` from `trigger: always_on` to `trigger: manual` and refactored `rules/engineering-governance.md` into explicit Lite (default fast-path, no auto-skill loading or git/script execution) vs `[STRICT]` dual-mode without automatic escalation.
  - Denoised all 10 `skills/*/SKILL.md` frontmatter `description` fields into concise 1–2 sentence single-intent/explicit-only triggers (removing generic auto-trigger keywords and cross-skill chaining).
  - Updated `scripts/verify-repo.ps1` (Check 3/5/7 targeting `docs/Repo_Index.md`, `templates/ship-template.ps1`, and an `always_on <= 1200` char budget gate), added `templates/ship-template.ps1`, and synced `docs/Feature_Map.md`, `docs/Architecture_and_Workflow.md`, and `README.md`.

## [2026-12-09] Cross-Domain Project Hygiene Templates & Audit Script
- **Base Commit**: `bd5cc76`
- **Details**:
  - Added cross-domain `.antigravityignore` template library under `templates/ignore/` (`common.antigravityignore`, `csharp.antigravityignore`, `bcb.antigravityignore`, `rtl.antigravityignore`).
  - Added `scripts/apply-project-hygiene.ps1` (default `-AuditOnly` read-only audit, `-Apply` to merge/create `.antigravityignore` and install `scripts/ship.ps1`) supporting `CSharp`, `BCB`, `RTL`, and `Firmware` profiles, checking `GEMINI.md <= 1200` chars, `.antigravityignore` coverage, project `SKILL.md` auto-trigger leftovers, and total always-on project rules budget.
  - Upgraded `templates/project-onboarding-prompts.md` to enforce the dual-layer memory architecture (`GEMINI.md <= 1200` chars + `docs/Project_Index.md`), `.antigravityignore`, and verify gates, and updated `skills/verification-harness-builder/SKILL.md` & `resources/verify-skill-template.md`.
  - Synced `scripts/verify-repo.ps1`, `docs/Repo_Index.md`, `README.md`, and `docs/Feature_Map.md` (`F-03`, `F-11`).

## [2026-12-09] Full Documentation Sync, PS 5.1 UTF-8 BOM Compatibility & Upgrade Guide
- **Base Commit**: `bd5cc76`
- **Details**:
  - Fixed Windows PowerShell 5.1 compatibility in `scripts/apply-project-hygiene.ps1` (replaced Chinese regex literals with ASCII `\uXXXX` escapes and confirmed UTF-8 reads), `templates/ship-template.ps1` (added `$env:GIT_PAGER = 'cat'` and `--no-pager`), and converted `scripts/verify-repo.ps1`, `scripts/apply-project-hygiene.ps1`, and `templates/ship-template.ps1` to UTF-8 with BOM.
  - Audited and synced all remaining documentation against the Lite/Strict dual-mode and single-intent trigger architecture: updated `README.md` (added Section 10 daily natural-language prompt examples & legacy project upgrade guide), `docs/Architecture_and_Workflow.md`, `templates/project-onboarding-prompts.md`, `skills/verification-harness-builder/SKILL.md`, `.agents/skills/verify-antigravity-ide-auto-setting/SKILL.md`, `scripts/sync-config.sh`, and `VerificationCoverageMatrix.md`.

## [2026-12-09] Multi-Language Ignore Profiles, Portable Verify Gate & Ship Upgrade Support
- **Base Commit**: `37dfb17`
- **Details**:
  - Added `templates/ignore/firmware.antigravityignore`, `templates/ignore/cpp.antigravityignore`, and `templates/ignore/rust.antigravityignore` (7 total `.antigravityignore` templates supporting single or hybrid stacks like `CSharp,Rust` and `CPP,Firmware,RTL`).
  - Enhanced `scripts/apply-project-hygiene.ps1`: expanded `-Profiles` to `CSharp, BCB, CPP, Rust, Firmware, RTL`, added check `(e)` detecting outdated `scripts/ship.ps1` (missing `GIT_PAGER`/`--no-pager`/UTF-8 BOM), and added `-UpdateShip` to safely upgrade existing `scripts/ship.ps1`.
  - Fixed cross-machine portability in `skills/verification-harness-builder/SKILL.md`, `resources/verify-skill-template.md`, `resources/guardrail-snippets.md`, and `templates/project-onboarding-prompts.md`: project `verify` scripts now embed self-contained `GEMINI.md <= 1200` & `.antigravityignore` checks instead of hardcoding `$HOME\.gemini\config`, and added Rust / `C# + Rust` hybrid FFI audit & verification guidance (also synced `skills/software-architecture-review/SKILL.md`).
  - Updated `scripts/verify-repo.ps1`, `docs/Repo_Index.md`, `README.md`, `docs/Feature_Map.md`, `docs/Architecture_and_Workflow.md`, and `VerificationCoverageMatrix.md`.

## [2026-12-09] Universal Dual-Layer Memory Templates & Multi-App Legacy Upgrade Guide
- **Base Commit**: `37dfb17`
- **Details**:
  - Added universal dual-layer memory templates `templates/GEMINI-slim-template.md` (<= 1200 chars guardrails + pointer) and `templates/Project_Index-template.md` (multi-stack module map, FFI/ABI boundaries, hardware timing, and verification entrypoints).
  - Upgraded `templates/project-onboarding-prompts.md` with a multi-app `-Profiles` lookup table (`CSharp`, `BCB`, `CPP`, `Rust`, `Firmware`, `RTL`, and hybrid combinations) and an enhanced Scenario 3 universal legacy project upgrade prompt (including `.antigravityignore` & `scripts/` in `git add` and instructions for non-Git folder snapshots).
  - Synced `scripts/verify-repo.ps1`, `docs/Repo_Index.md`, `README.md`, and `docs/Feature_Map.md` (`F-03`).
