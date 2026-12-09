<#
.SYNOPSIS
    Deterministic repository verification lever for Antigravity-IDE-Auto-Setting.
.DESCRIPTION
    Validates rules frontmatter, skill schema and folder-name alignment,
    relative path integrity, markdown code fence pairing, GEMINI/README index
    synchronization, and Change_Log.md append-only invariants.
    Compatible with Windows PowerShell 5.1+ and PowerShell 7+.
#>
[CmdletBinding()]
param(
    [string]$RepoRoot = '',
    [switch]$SkipGitAppendCheck,
    [switch]$TrackedOnly
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

try {
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [Console]::OutputEncoding = $utf8NoBom
    $OutputEncoding = $utf8NoBom
}
catch {
    # Ignore when running without an attached console handle
}

if ([string]::IsNullOrWhiteSpace($RepoRoot)) {
    $scriptDir = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
        $PSScriptRoot
    }
    elseif ($MyInvocation.MyCommand.Path) {
        Split-Path -Parent $MyInvocation.MyCommand.Path
    }
    else {
        (Get-Location).Path
    }
    $RepoRoot = Split-Path -Parent $scriptDir
}
$RepoRoot = (Resolve-Path $RepoRoot).Path

$script:Failures = New-Object System.Collections.Generic.List[string]
$script:ChecksRun = 0
$script:ChecksPassed = 0

function Add-CheckResult {
    param(
        [string]$Name,
        [bool]$Passed,
        [string]$Detail
    )
    $script:ChecksRun++
    if ($Passed) {
        $script:ChecksPassed++
        Write-Host "[PASS] $Name - $Detail" -ForegroundColor Green
    }
    else {
        $script:Failures.Add("$Name : $Detail")
        Write-Host "[FAIL] $Name - $Detail" -ForegroundColor Red
    }
}

function Get-FrontmatterBlock {
    param([string[]]$Lines)
    if ($null -eq $Lines -or $Lines.Count -lt 3) { return $null }
    if ($Lines[0].Trim() -ne '---') { return $null }
    $endIdx = -1
    for ($i = 1; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i].Trim() -eq '---') {
            $endIdx = $i
            break
        }
    }
    if ($endIdx -lt 1) { return $null }
    $map = @{}
    $currentKey = $null
    $blockMode = $false
    $blockLines = New-Object System.Collections.Generic.List[string]
    for ($j = 1; $j -lt $endIdx; $j++) {
        $line = $Lines[$j]
        if ($blockMode) {
            if ($line -match '^([A-Za-z0-9_-]+)\s*:\s*(.*)$' -and $line -notmatch '^\s') {
                $map[$currentKey] = ($blockLines -join ' ').Trim()
                $blockMode = $false
                # fall through to parse this line as a new top-level key
            }
            elseif ($line -match '^\s+(.*)$') {
                [void]$blockLines.Add($Matches[1].Trim())
                continue
            }
            elseif ([string]::IsNullOrWhiteSpace($line)) {
                [void]$blockLines.Add('')
                continue
            }
        }
        if (-not $blockMode -and $line -match '^([A-Za-z0-9_-]+)\s*:\s*(.*)$') {
            $currentKey = $Matches[1].Trim()
            $val = $Matches[2].Trim()
            if ($val -match '^[>|][+-]?$') {
                $blockMode = $true
                $blockLines.Clear()
                $map[$currentKey] = ''
            }
            else {
                $map[$currentKey] = $val.Trim('"').Trim("'")
            }
        }
    }
    if ($blockMode -and $null -ne $currentKey) {
        $map[$currentKey] = ($blockLines -join ' ').Trim()
    }
    return $map
}

function Read-Utf8Lines {
    param([string]$Path)
    $raw = [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
    $normalized = $raw -replace "`r`n", "`n" -replace "`r", "`n"
    if ($normalized.EndsWith("`n")) {
        $normalized = $normalized.Substring(0, $normalized.Length - 1)
    }
    if ($normalized.Length -eq 0) { return @() }
    return , ($normalized -split "`n")
}

function Invoke-GitUtf8Text {
    param(
        [string]$RepoPath,
        [string]$Arguments
    )
    $gitExe = (Get-Command git -ErrorAction Stop).Source
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $gitExe
    $psi.Arguments = "-C `"$RepoPath`" $Arguments"
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $psi.StandardErrorEncoding = [System.Text.Encoding]::UTF8
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true

    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo = $psi
    [void]$proc.Start()
    $errTask = $proc.StandardError.ReadToEndAsync()
    $stdOut = $proc.StandardOutput.ReadToEnd()
    $proc.WaitForExit()
    [void]$errTask.GetAwaiter().GetResult()
    return [PSCustomObject]@{
        ExitCode = $proc.ExitCode
        Output   = $stdOut
    }
}

Write-Host "Running repository verification lever on: $RepoRoot" -ForegroundColor Cyan

$trackedSet = $null
if ($TrackedOnly) {
    $lsRes = Invoke-GitUtf8Text -RepoPath $RepoRoot -Arguments '-c core.quotepath=false ls-files'
    if ($lsRes.ExitCode -ne 0) {
        throw "Failed to list tracked files with git ls-files on $RepoRoot"
    }
    $trackedList = $lsRes.Output -split "`r?`n"
    $trackedSet = New-Object System.Collections.Generic.HashSet[string] ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($tp in $trackedList) {
        if (-not [string]::IsNullOrWhiteSpace($tp)) {
            [void]$trackedSet.Add(($tp -replace '/', '\'))
        }
    }
}

# 1. Rules YAML Frontmatter Check
$rulesDir = Join-Path $RepoRoot 'rules'
$ruleFiles = @(Get-ChildItem -Path $rulesDir -Filter '*.md' -File -ErrorAction SilentlyContinue)
if ($TrackedOnly) {
    $ruleFiles = @($ruleFiles | Where-Object { $trackedSet.Contains($_.FullName.Substring($RepoRoot.Length + 1)) })
}
if ($ruleFiles.Count -eq 0) {
    Add-CheckResult -Name 'Rules Frontmatter' -Passed $false -Detail 'No markdown files found in rules/'
}
else {
    $ruleErrors = @()
    foreach ($rf in $ruleFiles) {
        $lines = Read-Utf8Lines -Path $rf.FullName
        $fm = Get-FrontmatterBlock -Lines $lines
        if ($null -eq $fm) {
            $ruleErrors += "$($rf.Name): missing YAML frontmatter"
            continue
        }
        if (-not $fm.ContainsKey('description') -or [string]::IsNullOrWhiteSpace($fm['description'])) {
            $ruleErrors += "$($rf.Name): missing 'description'"
        }
        if (-not $fm.ContainsKey('trigger') -or [string]::IsNullOrWhiteSpace($fm['trigger'])) {
            $ruleErrors += "$($rf.Name): missing 'trigger'"
        }
    }
    Add-CheckResult -Name 'Rules Frontmatter' -Passed ($ruleErrors.Count -eq 0) -Detail $(if ($ruleErrors.Count -eq 0) { "$($ruleFiles.Count) rule file(s) valid" } else { $ruleErrors -join '; ' })
}

# 2. Skills Directory & Frontmatter Schema Check (Global skills/ + Project .agents/skills/)
$skillsDir = Join-Path $RepoRoot 'skills'
$skillDirs = @(Get-ChildItem -Path $skillsDir -Directory -ErrorAction SilentlyContinue | Sort-Object Name)
$localSkillsDir = Join-Path $RepoRoot '.agents\skills'
$localSkillDirs = @(Get-ChildItem -Path $localSkillsDir -Directory -ErrorAction SilentlyContinue | Sort-Object Name)
if ($TrackedOnly) {
    $skillDirs = @($skillDirs | Where-Object { $trackedSet.Contains("skills\$($_.Name)\SKILL.md") })
    $localSkillDirs = @($localSkillDirs | Where-Object { $trackedSet.Contains(".agents\skills\$($_.Name)\SKILL.md") })
}
$skillErrors = @()

function Test-SkillDirectorySet {
    param(
        [System.IO.DirectoryInfo[]]$Dirs,
        [string]$Prefix
    )
    $errs = @()
    foreach ($sd in $Dirs) {
        $skillMd = Join-Path $sd.FullName 'SKILL.md'
        if (-not (Test-Path $skillMd)) {
            $errs += "$Prefix$($sd.Name): missing SKILL.md"
            continue
        }
        $lines = Read-Utf8Lines -Path $skillMd
        $fm = Get-FrontmatterBlock -Lines $lines
        if ($null -eq $fm) {
            $errs += "$Prefix$($sd.Name)/SKILL.md: missing YAML frontmatter"
            continue
        }
        if (-not $fm.ContainsKey('name') -or $fm['name'] -cne $sd.Name) {
            $actual = if ($fm.ContainsKey('name')) { $fm['name'] } else { '<missing>' }
            $errs += "$Prefix$($sd.Name)/SKILL.md: frontmatter name '$actual' != folder '$($sd.Name)'"
        }
        if ($sd.Name -cnotmatch '^[a-z0-9]+(-[a-z0-9]+)*$') {
            $errs += "$Prefix$($sd.Name): skill folder name must be lowercase-hyphenated"
        }
        if (-not $fm.ContainsKey('description') -or [string]::IsNullOrWhiteSpace($fm['description'])) {
            $errs += "$Prefix$($sd.Name)/SKILL.md: missing 'description'"
        }
    }
    return , $errs
}

if ($skillDirs.Count -eq 0) {
    $skillErrors += 'No skill directories found in skills/'
}
else {
    $skillErrors += Test-SkillDirectorySet -Dirs $skillDirs -Prefix 'skills/'
}
if ($localSkillDirs.Count -gt 0) {
    $skillErrors += Test-SkillDirectorySet -Dirs $localSkillDirs -Prefix '.agents/skills/'
}
$totalSkillCount = $skillDirs.Count + $localSkillDirs.Count
Add-CheckResult -Name 'Skills Schema' -Passed ($skillErrors.Count -eq 0) -Detail $(if ($skillErrors.Count -eq 0) { "$($skillDirs.Count) global + $($localSkillDirs.Count) local skill(s) match folder names & schema ($totalSkillCount total)" } else { $skillErrors -join '; ' })

# 3. Relative Resource & Cross-Skill Link Integrity Check
$geminiPath = Join-Path $RepoRoot 'GEMINI.md'
$repoIndexPath = Join-Path $RepoRoot 'docs\Repo_Index.md'
$readmePath = Join-Path $RepoRoot 'README.md'
$linkErrors = @()
$checkedLinks = 0
$pattern = '`((?:\.\./|resources/|references/|scripts/|rules/|templates/|skills/)[^`\s]+)`'
$filesToScan = @()
foreach ($sd in ($skillDirs + $localSkillDirs)) {
    $skillMd = Join-Path $sd.FullName 'SKILL.md'
    if (Test-Path $skillMd) { $filesToScan += Get-Item $skillMd }
}
foreach ($rootDoc in @('GEMINI.md', 'README.md', 'docs\Repo_Index.md', 'docs\Feature_Map.md', 'docs\Architecture_and_Workflow.md')) {
    $p = Join-Path $RepoRoot $rootDoc
    if (Test-Path $p) { $filesToScan += Get-Item $p }
}

foreach ($f in $filesToScan) {
    $lines = Read-Utf8Lines -Path $f.FullName
    $isIndexDoc = ($f.FullName -eq $geminiPath -or $f.FullName -eq $repoIndexPath)
    foreach ($line in $lines) {
        $rowSkillDir = $null
        if ($isIndexDoc -and $line -match '`(skills/[A-Za-z0-9_-]+)/?`') {
            $rowSkillDir = Join-Path $RepoRoot ($Matches[1] -replace '/', [System.IO.Path]::DirectorySeparatorChar)
        }
        $rxMatches = [regex]::Matches($line, $pattern)
        foreach ($m in $rxMatches) {
            $rel = $m.Groups[1].Value.TrimEnd('/', '.', ',', ';', ':')
            # Skip template placeholders or wildcard globs
            if ($rel -match '[\*<>]' -or $rel -match 'XXXX' -or $rel -match '\.\.\.' -or $rel -eq 'skills' -or $rel -eq 'rules' -or $rel -eq 'templates' -or $rel -eq 'scripts' -or $rel -eq 'resources' -or $rel -eq 'references') {
                continue
            }
            if ($rel.StartsWith('../')) {
                $baseDir = $f.DirectoryName
            }
            elseif ($rel.StartsWith('resources/') -or $rel.StartsWith('references/')) {
                if ($isIndexDoc -and $null -ne $rowSkillDir) {
                    $baseDir = $rowSkillDir
                }
                else {
                    $baseDir = $f.DirectoryName
                }
            }
            elseif ($rel.StartsWith('scripts/')) {
                if ($isIndexDoc -and $null -ne $rowSkillDir -and (Test-Path (Join-Path $rowSkillDir ($rel -replace '/', [System.IO.Path]::DirectorySeparatorChar)))) {
                    $baseDir = $rowSkillDir
                }
                elseif ((-not $isIndexDoc) -and (Test-Path (Join-Path $f.DirectoryName ($rel -replace '/', [System.IO.Path]::DirectorySeparatorChar)))) {
                    $baseDir = $f.DirectoryName
                }
                else {
                    $baseDir = $RepoRoot
                }
            }
            else {
                $baseDir = $RepoRoot
            }
            $resolved = Join-Path $baseDir ($rel -replace '/', [System.IO.Path]::DirectorySeparatorChar)
            $checkedLinks++
            if (-not (Test-Path $resolved)) {
                $linkErrors += "$($f.FullName.Substring($RepoRoot.Length + 1)): broken ref '$rel'"
            }
        }
    }
}
Add-CheckResult -Name 'Link Integrity' -Passed ($linkErrors.Count -eq 0) -Detail $(if ($linkErrors.Count -eq 0) { "$checkedLinks relative reference(s) verified" } else { $linkErrors -join '; ' })

# 4. Markdown Code Fence Pairing Check
$mdFiles = @(Get-ChildItem -Path $RepoRoot -Filter '*.md' -Recurse -File | Where-Object { $_.FullName -notmatch '\\\.git\\' })
if ($TrackedOnly) {
    $mdFiles = @($mdFiles | Where-Object { $trackedSet.Contains($_.FullName.Substring($RepoRoot.Length + 1)) })
}
$fenceErrors = @()
foreach ($mf in $mdFiles) {
    $lines = Read-Utf8Lines -Path $mf.FullName
    $fenceCount = 0
    foreach ($ln in $lines) {
        if ($ln -match '^\s*```') {
            $fenceCount++
        }
    }
    if (($fenceCount % 2) -ne 0) {
        $relPath = $mf.FullName.Substring($RepoRoot.Length + 1)
        $fenceErrors += "$relPath (unbalanced code fences: $fenceCount)"
    }
}
Add-CheckResult -Name 'Markdown Fences' -Passed ($fenceErrors.Count -eq 0) -Detail $(if ($fenceErrors.Count -eq 0) { "$($mdFiles.Count) markdown file(s) have balanced fences" } else { $fenceErrors -join '; ' })

# 5. SSOT Index Synchronization (docs/Repo_Index.md & README.md vs skills/ & scripts/)
$indexErrors = @()
$repoIndexText = if (Test-Path $repoIndexPath) { [System.IO.File]::ReadAllText($repoIndexPath, [System.Text.Encoding]::UTF8) } else { '' }
$readmeText = if (Test-Path $readmePath) { [System.IO.File]::ReadAllText($readmePath, [System.Text.Encoding]::UTF8) } else { '' }

foreach ($sd in $skillDirs) {
    if ($repoIndexText -notmatch [regex]::Escape($sd.Name)) {
        $indexErrors += "docs/Repo_Index.md missing skill '$($sd.Name)'"
    }
    if ($readmeText -notmatch [regex]::Escape($sd.Name)) {
        $indexErrors += "README.md missing skill '$($sd.Name)'"
    }
}
foreach ($rf in $ruleFiles) {
    $rEsc = [regex]::Escape($rf.Name)
    if ($repoIndexText -notmatch $rEsc) {
        $indexErrors += "docs/Repo_Index.md missing rule '$($rf.Name)'"
    }
    if ($readmeText -notmatch $rEsc) {
        $indexErrors += "README.md missing rule '$($rf.Name)'"
    }
}
foreach ($assetName in @('verify-repo.ps1', 'sync-config.ps1', 'sync-config.sh', 'apply-project-hygiene.ps1')) {
    $scriptPath = Join-Path $RepoRoot "scripts\$assetName"
    if (Test-Path $scriptPath) {
        $esc = [regex]::Escape($assetName)
        if ($repoIndexText -notmatch $esc) {
            $indexErrors += "docs/Repo_Index.md missing scripts/$assetName"
        }
        if ($readmeText -notmatch $esc) {
            $indexErrors += "README.md missing scripts/$assetName"
        }
    }
}
$requiredAssets = @('Repo_Index\.md', 'Feature_Map\.md', 'Architecture_and_Workflow\.md', 'ship-template\.ps1', 'GEMINI-slim-template\.md', 'Project_Index-template\.md', 'common\.antigravityignore', 'cpp\.antigravityignore', 'rust\.antigravityignore', 'firmware\.antigravityignore', 'pre-commit', '\.gitattributes')
foreach ($lsd in $localSkillDirs) {
    $requiredAssets += [regex]::Escape($lsd.Name)
}
foreach ($assetPattern in $requiredAssets) {
    if ($repoIndexText -notmatch $assetPattern) {
        $indexErrors += "docs/Repo_Index.md missing reference matching '$assetPattern'"
    }
    if ($readmeText -notmatch $assetPattern) {
        $indexErrors += "README.md missing reference matching '$assetPattern'"
    }
}
Add-CheckResult -Name 'SSOT Index Sync' -Passed ($indexErrors.Count -eq 0) -Detail $(if ($indexErrors.Count -eq 0) { "docs/Repo_Index.md and README.md cover all $($skillDirs.Count) global skills, $($localSkillDirs.Count) local verify skill(s), docs, templates, .gitattributes, pre-commit, and scripts" } else { $indexErrors -join '; ' })

# 6. Change_Log.md Append-Only Invariant Check
$changeLogPath = Join-Path $RepoRoot 'Change_Log.md'
if ($SkipGitAppendCheck) {
    Write-Host '[INFO] Change_Log Append-Only - Skipped via -SkipGitAppendCheck' -ForegroundColor Yellow
}
elseif (-not (Test-Path $changeLogPath)) {
    Add-CheckResult -Name 'Change_Log Append-Only' -Passed $false -Detail 'Change_Log.md not found'
}
else {
    $gitExists = Get-Command git -ErrorAction SilentlyContinue
    if ($null -eq $gitExists -or -not (Test-Path (Join-Path $RepoRoot '.git'))) {
        Add-CheckResult -Name 'Change_Log Append-Only' -Passed $false -Detail 'Git repository not detected for append-only verification'
    }
    else {
        $showRes = Invoke-GitUtf8Text -RepoPath $RepoRoot -Arguments 'show HEAD:Change_Log.md'
        if ($showRes.ExitCode -ne 0) {
            Add-CheckResult -Name 'Change_Log Append-Only' -Passed $false -Detail 'Unable to read HEAD:Change_Log.md'
        }
        else {
            $headNorm = ($showRes.Output -replace "`r`n", "`n" -replace "`r", "`n").TrimEnd("`n")
            $headLines = if ($headNorm.Length -eq 0) { @() } else { , ($headNorm -split "`n") }
            $currLines = Read-Utf8Lines -Path $changeLogPath
            $appendOk = $true
            $mismatchMsg = ''
            if ($currLines.Count -lt $headLines.Count) {
                $appendOk = $false
                $mismatchMsg = "Current line count ($($currLines.Count)) < HEAD line count ($($headLines.Count))"
            }
            else {
                for ($k = 0; $k -lt $headLines.Count; $k++) {
                    if ($currLines[$k] -ne $headLines[$k]) {
                        $appendOk = $false
                        $mismatchMsg = "Historical line $($k + 1) modified (violates APPEND ONLY)"
                        break
                    }
                }
            }
            Add-CheckResult -Name 'Change_Log Append-Only' -Passed $appendOk -Detail $(if ($appendOk) { "All $($headLines.Count) historical line(s) preserved; total lines: $($currLines.Count)" } else { $mismatchMsg })
        }
    }
}

# 7. Self-Dogfooding, Token-Budget & Drift Gate
$dogfoodErrors = @()
$featureMapPath = Join-Path $RepoRoot 'docs\Feature_Map.md'
$archGuidePath = Join-Path $RepoRoot 'docs\Architecture_and_Workflow.md'
$shipTplPath = Join-Path $RepoRoot 'templates\ship-template.ps1'
$geminiSlimTplPath = Join-Path $RepoRoot 'templates\GEMINI-slim-template.md'
$projIdxTplPath = Join-Path $RepoRoot 'templates\Project_Index-template.md'
$hygienePsPath = Join-Path $RepoRoot 'scripts\apply-project-hygiene.ps1'
$ignoreTplDir = Join-Path $RepoRoot 'templates\ignore'
$preCommitHook = Join-Path $RepoRoot '.githooks\pre-commit'
$gitAttrsPath = Join-Path $RepoRoot '.gitattributes'
$syncPsPath = Join-Path $RepoRoot 'scripts\sync-config.ps1'
$syncShPath = Join-Path $RepoRoot 'scripts\sync-config.sh'
$verifyLocalSkills = @($localSkillDirs | Where-Object { $_.Name -like 'verify-*' })

if (-not (Test-Path $repoIndexPath)) { $dogfoodErrors += 'Missing docs/Repo_Index.md' }
if (-not (Test-Path $featureMapPath)) { $dogfoodErrors += 'Missing docs/Feature_Map.md' }
if (-not (Test-Path $archGuidePath)) { $dogfoodErrors += 'Missing docs/Architecture_and_Workflow.md' }
if (-not (Test-Path $shipTplPath)) { $dogfoodErrors += 'Missing templates/ship-template.ps1' }
if (-not (Test-Path $geminiSlimTplPath)) { $dogfoodErrors += 'Missing templates/GEMINI-slim-template.md' }
if (-not (Test-Path $projIdxTplPath)) { $dogfoodErrors += 'Missing templates/Project_Index-template.md' }
if (-not (Test-Path $hygienePsPath)) { $dogfoodErrors += 'Missing scripts/apply-project-hygiene.ps1' }
foreach ($igName in @('common.antigravityignore', 'csharp.antigravityignore', 'bcb.antigravityignore', 'cpp.antigravityignore', 'rust.antigravityignore', 'firmware.antigravityignore', 'rtl.antigravityignore')) {
    if (-not (Test-Path (Join-Path $ignoreTplDir $igName))) { $dogfoodErrors += "Missing templates/ignore/$igName" }
}
if ($verifyLocalSkills.Count -eq 0) { $dogfoodErrors += 'Missing .agents/skills/verify-* skill' }
if (-not (Test-Path $preCommitHook)) { $dogfoodErrors += 'Missing .githooks/pre-commit' }
if (-not (Test-Path $gitAttrsPath)) { $dogfoodErrors += 'Missing .gitattributes' }
if (-not (Test-Path $syncPsPath)) { $dogfoodErrors += 'Missing scripts/sync-config.ps1' }
if (-not (Test-Path $syncShPath)) { $dogfoodErrors += 'Missing scripts/sync-config.sh' }
if ($readmeText -match '01~03') {
    $dogfoodErrors += "README.md contains stale '01~03' reference (expected 01~04 + Feature_Map)"
}
# Guard against accidental bloat of always-on global rules (GEMINI.md + always_on rules <= 1200 chars)
$alwaysOnChars = 0
if (Test-Path $geminiPath) {
    $alwaysOnChars += ([System.IO.File]::ReadAllText($geminiPath, [System.Text.Encoding]::UTF8)).Length
}
foreach ($rf in $ruleFiles) {
    $rLines = Read-Utf8Lines -Path $rf.FullName
    $rFm = Get-FrontmatterBlock -Lines $rLines
    if ($null -ne $rFm -and $rFm.ContainsKey('trigger') -and $rFm['trigger'] -eq 'always_on') {
        $alwaysOnChars += ([System.IO.File]::ReadAllText($rf.FullName, [System.Text.Encoding]::UTF8)).Length
    }
}
if ($alwaysOnChars -gt 1200) {
    $dogfoodErrors += "Always-on GEMINI.md + rules exceed 1200 chars ($alwaysOnChars chars)"
}
Add-CheckResult -Name 'Dogfooding & Drift Gate' -Passed ($dogfoodErrors.Count -eq 0) -Detail $(if ($dogfoodErrors.Count -eq 0) { "Self-dogfooding assets, always-on budget ($alwaysOnChars/1200 chars), .gitattributes, Architecture guide, and README drift check all pass" } else { $dogfoodErrors -join '; ' })

Write-Host ''
Write-Host "Summary: $($script:ChecksPassed)/$($script:ChecksRun) checks passed." -ForegroundColor $(if ($script:Failures.Count -eq 0) { 'Green' } else { 'Red' })
if ($script:Failures.Count -gt 0) {
    exit 1
}
exit 0
