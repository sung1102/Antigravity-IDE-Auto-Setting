<#
.SYNOPSIS
    Local one-command verify + git status/commit/push helper template.
.DESCRIPTION
    Copy this file to <ProjectRoot>/scripts/ship.ps1 to run project verification,
    inspect git diff/status, and optionally commit & push locally without spending
    AI agent tool-call quota. Compatible with Windows PowerShell 5.1+.
#>
[CmdletBinding()]
param(
    [string]$ProjectRoot = '.',
    [string]$VerifyScript = '',
    [string]$CommitMessage = '',
    [string]$Remote = 'origin',
    [string]$Branch = '',
    [switch]$Push,
    [switch]$SkipVerify
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$env:GIT_PAGER = 'cat'

try {
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [Console]::OutputEncoding = $utf8NoBom
    $OutputEncoding = $utf8NoBom
}
catch {
    # Ignore when running without an attached console handle
}

$root = (Resolve-Path -LiteralPath $ProjectRoot).Path

if (-not $SkipVerify) {
    if ([string]::IsNullOrWhiteSpace($VerifyScript)) {
        foreach ($cand in @('scripts\verify.ps1', 'scripts\verify-repo.ps1')) {
            $p = Join-Path $root $cand
            if (Test-Path -LiteralPath $p) {
                $VerifyScript = $p
                break
            }
        }
    }
    elseif (-not [System.IO.Path]::IsPathRooted($VerifyScript)) {
        $VerifyScript = Join-Path $root $VerifyScript
    }

    if (-not [string]::IsNullOrWhiteSpace($VerifyScript) -and (Test-Path -LiteralPath $VerifyScript)) {
        Write-Host "[SHIP] Running verify script: $VerifyScript" -ForegroundColor Cyan
        & powershell -ExecutionPolicy Bypass -File $VerifyScript
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[SHIP] Verification failed (exit $LASTEXITCODE). Aborting ship." -ForegroundColor Red
            exit $LASTEXITCODE
        }
    }
    else {
        Write-Host '[SHIP] No verify script found; skipping verify step.' -ForegroundColor Yellow
    }
}

$gitCmd = Get-Command git -ErrorAction SilentlyContinue
if ($null -eq $gitCmd -or -not (Test-Path -LiteralPath (Join-Path $root '.git'))) {
    Write-Host '[SHIP] Not a Git repository; done.' -ForegroundColor Yellow
    exit 0
}

Write-Host '[SHIP] Git status & diff summary:' -ForegroundColor Cyan
& git --no-pager -C $root status -sb
& git --no-pager -C $root diff --stat

$porcelain = @(& git -C $root -c core.quotepath=false status --porcelain)
if ($porcelain.Count -eq 0) {
    Write-Host '[SHIP] Working tree clean; nothing to commit.' -ForegroundColor Green
}
elseif (-not [string]::IsNullOrWhiteSpace($CommitMessage)) {
    & git -C $root add -A
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    & git -C $root commit -m $CommitMessage
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    Write-Host "[SHIP] Committed: $CommitMessage" -ForegroundColor Green
}
else {
    Write-Host '[SHIP] Changes present. Re-run with -CommitMessage "<msg>" (and -Push) to commit/push.' -ForegroundColor Yellow
    exit 0
}

if ($Push) {
    if ([string]::IsNullOrWhiteSpace($Branch)) {
        $Branch = (& git -C $root rev-parse --abbrev-ref HEAD).Trim()
    }
    Write-Host "[SHIP] Pushing $Branch -> $Remote..." -ForegroundColor Cyan
    & git -C $root push $Remote $Branch
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    Write-Host "[SHIP] Pushed successfully." -ForegroundColor Green
}

exit 0
