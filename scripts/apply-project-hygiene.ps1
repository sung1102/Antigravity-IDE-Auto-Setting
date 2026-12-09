<#
.SYNOPSIS
    Cross-project token-hygiene audit and initializer (C# / BCB / RTL / Firmware).
.DESCRIPTION
    Audits any target project for:
      (a) Project GEMINI.md length <= 1200 chars
      (b) Presence and profile coverage of .antigravityignore
      (c) Leftover auto-trigger phrases in .agents/skills/*/SKILL.md
      (d) Total always-on project rules character budget
    Runs in read-only audit mode by default (-AuditOnly). Pass -Apply to
    create/merge .antigravityignore and copy templates/ship-template.ps1.
    Compatible with Windows PowerShell 5.1+ and PowerShell 7+.
#>
[CmdletBinding()]
param(
    [string]$ProjectRoot = '.',
    [ValidateSet('CSharp', 'BCB', 'RTL', 'Firmware')]
    [string[]]$Profiles = @(),
    [switch]$AuditOnly,
    [switch]$Apply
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

if (-not (Test-Path -LiteralPath $ProjectRoot -PathType Container)) {
    Write-Error "ProjectRoot not found: $ProjectRoot"
    exit 1
}
$targetRoot = (Resolve-Path -LiteralPath $ProjectRoot).Path

$scriptDir = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
    $PSScriptRoot
}
elseif ($MyInvocation.MyCommand.Path) {
    Split-Path -Parent $MyInvocation.MyCommand.Path
}
else {
    Join-Path (Get-Location).Path 'scripts'
}
$configRoot = Split-Path -Parent $scriptDir
$ignoreDir = Join-Path $configRoot 'templates\ignore'
$shipTplPath = Join-Path $configRoot 'templates\ship-template.ps1'

$doApply = ($Apply.IsPresent -and (-not $AuditOnly.IsPresent))
if ($Apply.IsPresent -and $AuditOnly.IsPresent) {
    Write-Host '[INFO] Both -Apply and -AuditOnly specified; staying in read-only audit mode.' -ForegroundColor Yellow
}

$script:PassCount = 0
$script:WarnCount = 0

function Write-ReportItem {
    param(
        [string]$Check,
        [bool]$IsPass,
        [string]$Message
    )
    if ($IsPass) {
        $script:PassCount++
        Write-Host "[PASS] $Check - $Message" -ForegroundColor Green
    }
    else {
        $script:WarnCount++
        Write-Host "[WARN] $Check - $Message" -ForegroundColor Yellow
    }
}

function Read-Utf8Text {
    param([string]$Path)
    return [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
}

function Get-IgnorePatternsFromFile {
    param([string]$Path)
    $list = New-Object System.Collections.Generic.List[string]
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $list }
    $raw = Read-Utf8Text -Path $Path
    foreach ($ln in ($raw -split "`r?`n")) {
        $trimmed = $ln.Trim()
        if ([string]::IsNullOrWhiteSpace($trimmed) -or $trimmed.StartsWith('#')) { continue }
        [void]$list.Add($trimmed)
    }
    return $list
}

function Get-ExpectedIgnorePatterns {
    param([string[]]$SelectedProfiles)
    $ordered = New-Object System.Collections.Generic.List[string]
    $seen = New-Object System.Collections.Generic.HashSet[string] ([System.StringComparer]::Ordinal)

    $addRange = {
        param([string[]]$Items)
        foreach ($it in $Items) {
            if (-not [string]::IsNullOrWhiteSpace($it) -and $seen.Add($it)) {
                [void]$ordered.Add($it)
            }
        }
    }

    & $addRange (Get-IgnorePatternsFromFile -Path (Join-Path $ignoreDir 'common.antigravityignore'))

    foreach ($prof in $SelectedProfiles) {
        switch ($prof) {
            'CSharp'   { & $addRange (Get-IgnorePatternsFromFile -Path (Join-Path $ignoreDir 'csharp.antigravityignore')) }
            'BCB'      { & $addRange (Get-IgnorePatternsFromFile -Path (Join-Path $ignoreDir 'bcb.antigravityignore')) }
            'RTL'      { & $addRange (Get-IgnorePatternsFromFile -Path (Join-Path $ignoreDir 'rtl.antigravityignore')) }
            'Firmware' { & $addRange @('build/', 'Debug/', 'Release/', '*.elf', '*.hex', '*.bin', '*.map', '*.lst', '*.o', '*.d') }
        }
    }
    return , $ordered.ToArray()
}

$expectedPatterns = Get-ExpectedIgnorePatterns -SelectedProfiles $Profiles
$ignorePath = Join-Path $targetRoot '.antigravityignore'

if ($doApply) {
    Write-Host "[APPLY] Applying hygiene assets to: $targetRoot" -ForegroundColor Cyan

    # 1. Create or merge .antigravityignore
    $existingLines = New-Object System.Collections.Generic.List[string]
    $existingSet = New-Object System.Collections.Generic.HashSet[string] ([System.StringComparer]::Ordinal)
    if (Test-Path -LiteralPath $ignorePath -PathType Leaf) {
        $currRaw = Read-Utf8Text -Path $ignorePath
        foreach ($ln in ($currRaw -split "`r?`n")) {
            [void]$existingLines.Add($ln)
            $t = $ln.Trim()
            if (-not [string]::IsNullOrWhiteSpace($t) -and -not $t.StartsWith('#')) {
                [void]$existingSet.Add($t)
            }
        }
    }
    else {
        [void]$existingLines.Add('# Antigravity Context Ignore Rules (Generated by apply-project-hygiene.ps1)')
    }

    $addedCount = 0
    foreach ($pat in $expectedPatterns) {
        if ($existingSet.Add($pat)) {
            [void]$existingLines.Add($pat)
            $addedCount++
        }
    }
    $outContent = (($existingLines | Where-Object { $null -ne $_ }) -join "`r`n").TrimEnd() + "`r`n"
    [System.IO.File]::WriteAllText($ignorePath, $outContent, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "[APPLY] .antigravityignore updated (added $addedCount pattern(s)) -> $ignorePath" -ForegroundColor Green

    # 2. Copy ship-template.ps1 -> scripts/ship.ps1 if missing
    $targetScriptsDir = Join-Path $targetRoot 'scripts'
    $targetShipPath = Join-Path $targetScriptsDir 'ship.ps1'
    if (-not (Test-Path -LiteralPath $shipTplPath -PathType Leaf)) {
        Write-Host "[WARN] Template not found: $shipTplPath" -ForegroundColor Yellow
    }
    elseif (Test-Path -LiteralPath $targetShipPath -PathType Leaf) {
        Write-Host "[SKIP] scripts/ship.ps1 already exists -> $targetShipPath" -ForegroundColor Yellow
    }
    else {
        if (-not (Test-Path -LiteralPath $targetScriptsDir -PathType Container)) {
            New-Item -ItemType Directory -Force -Path $targetScriptsDir | Out-Null
        }
        Copy-Item -LiteralPath $shipTplPath -Destination $targetShipPath
        Write-Host "[APPLY] Copied ship-template.ps1 -> $targetShipPath" -ForegroundColor Green
    }
}

Write-Host ''
Write-Host ("=== Project Hygiene Audit: {0} (Profiles: {1}) ===" -f $targetRoot, $(if ($Profiles.Count -gt 0) { $Profiles -join ', ' } else { 'Common' })) -ForegroundColor Cyan

# (a) Check project GEMINI.md <= 1200 chars
$geminiPath = Join-Path $targetRoot 'GEMINI.md'
$geminiChars = 0
if (-not (Test-Path -LiteralPath $geminiPath -PathType Leaf)) {
    Write-ReportItem -Check '(a) Project GEMINI.md Budget' -IsPass $false -Message 'GEMINI.md not found (recommend dual-layer memory: slim GEMINI.md <= 1200 chars + docs/Project_Index.md)'
}
else {
    $geminiChars = (Read-Utf8Text -Path $geminiPath).Length
    if ($geminiChars -le 1200) {
        Write-ReportItem -Check '(a) Project GEMINI.md Budget' -IsPass $true -Message "$geminiChars/1200 chars"
    }
    else {
        Write-ReportItem -Check '(a) Project GEMINI.md Budget' -IsPass $false -Message "$geminiChars/1200 chars (over budget; move full index to docs/Project_Index.md)"
    }
}

# (b) Check .antigravityignore exists and covers selected profile patterns
if (-not (Test-Path -LiteralPath $ignorePath -PathType Leaf)) {
    Write-ReportItem -Check '(b) .antigravityignore Coverage' -IsPass $false -Message ".antigravityignore missing (re-run with -Apply to generate for Profiles: $(if ($Profiles.Count -gt 0) { $Profiles -join ',' } else { 'Common' }))"
}
else {
    $presentSet = New-Object System.Collections.Generic.HashSet[string] ([System.StringComparer]::Ordinal)
    foreach ($p in (Get-IgnorePatternsFromFile -Path $ignorePath)) {
        [void]$presentSet.Add($p)
    }
    $missing = @($expectedPatterns | Where-Object { -not $presentSet.Contains($_) })
    if ($missing.Count -eq 0) {
        Write-ReportItem -Check '(b) .antigravityignore Coverage' -IsPass $true -Message "covers all $($expectedPatterns.Count) expected rule(s)"
    }
    else {
        $preview = ($missing | Select-Object -First 8) -join ', '
        $suffix = if ($missing.Count -gt 8) { ", ... (+$($missing.Count - 8) more)" } else { '' }
        Write-ReportItem -Check '(b) .antigravityignore Coverage' -IsPass $false -Message "missing $($missing.Count) rule(s): $preview$suffix"
    }
}

# (c) Scan .agents/skills/*/SKILL.md (and legacy .agent/skills/*/SKILL.md) for auto-trigger wording
$autoTriggerRegex = '\u5f37\u5236\u8abf\u7528|\u81ea\u52d5\u89f8\u767c|\u81ea\u52d5\u8abf\u7528|\u81ea\u52d5\u555f\u52d5'
$skillFiles = @()
foreach ($dotDir in @('.agents', '.agent')) {
    $skRoot = Join-Path $targetRoot "$dotDir\skills"
    if (Test-Path -LiteralPath $skRoot -PathType Container) {
        $skillFiles += @(Get-ChildItem -LiteralPath $skRoot -Filter 'SKILL.md' -Recurse -File -ErrorAction SilentlyContinue)
    }
}
if ($skillFiles.Count -eq 0) {
    Write-ReportItem -Check '(c) Project Skills Auto-Trigger Scan' -IsPass $true -Message 'no project SKILL.md files found'
}
else {
    $badSkills = @()
    foreach ($sf in $skillFiles) {
        $text = Read-Utf8Text -Path $sf.FullName
        if ($text -match $autoTriggerRegex) {
            $rel = $sf.FullName.Substring($targetRoot.Length + 1)
            $badSkills += "$rel (matched '$($Matches[0])')"
        }
    }
    if ($badSkills.Count -eq 0) {
        Write-ReportItem -Check '(c) Project Skills Auto-Trigger Scan' -IsPass $true -Message "$($skillFiles.Count) project SKILL.md file(s) clean"
    }
    else {
        Write-ReportItem -Check '(c) Project Skills Auto-Trigger Scan' -IsPass $false -Message ($badSkills -join '; ')
    }
}

# (d) Total always-on project rules character budget (GEMINI.md + AGENTS.md + always_on rules)
$alwaysOnTotal = $geminiChars
$ruleSources = @()
if ($geminiChars -gt 0) { $ruleSources += "GEMINI.md($geminiChars)" }

$agentsMdPath = Join-Path $targetRoot 'AGENTS.md'
if (Test-Path -LiteralPath $agentsMdPath -PathType Leaf) {
    $ac = (Read-Utf8Text -Path $agentsMdPath).Length
    $alwaysOnTotal += $ac
    $ruleSources += "AGENTS.md($ac)"
}

foreach ($dotDir in @('.agents', '.agent')) {
    $rulesRoot = Join-Path $targetRoot "$dotDir\rules"
    if (Test-Path -LiteralPath $rulesRoot -PathType Container) {
        $mdRules = @(Get-ChildItem -LiteralPath $rulesRoot -Filter '*.md' -File -ErrorAction SilentlyContinue)
        foreach ($rf in $mdRules) {
            $raw = Read-Utf8Text -Path $rf.FullName
            $isAlwaysOn = $false
            if ($raw -match '(?s)^---\r?\n(.*?)\r?\n---') {
                if ($Matches[1] -match '(?m)^trigger\s*:\s*always_on\b') {
                    $isAlwaysOn = $true
                }
            }
            else {
                # Standalone rule without explicit trigger defaults to active in directory scope
                $isAlwaysOn = $true
            }
            if ($isAlwaysOn) {
                $alwaysOnTotal += $raw.Length
                $rel = $rf.FullName.Substring($targetRoot.Length + 1)
                $ruleSources += "$rel($($raw.Length))"
            }
        }
    }
}

$srcDesc = if ($ruleSources.Count -gt 0) { $ruleSources -join ' + ' } else { 'none' }
if ($alwaysOnTotal -le 1200) {
    Write-ReportItem -Check '(d) Total Always-On Project Rules' -IsPass $true -Message "$alwaysOnTotal/1200 chars [$srcDesc]"
}
else {
    Write-ReportItem -Check '(d) Total Always-On Project Rules' -IsPass $false -Message "$alwaysOnTotal/1200 chars (over budget) [$srcDesc]"
}

Write-Host ''
Write-Host "Hygiene Summary: PASS=$($script:PassCount), WARN=$($script:WarnCount)" -ForegroundColor $(if ($script:WarnCount -eq 0) { 'Green' } else { 'Yellow' })
exit 0
