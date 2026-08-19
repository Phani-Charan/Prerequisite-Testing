<#
.SYNOPSIS
    Runs local quality checks, link validation, and experiment sandbox verification.
.DESCRIPTION
    Validates Markdown links, checks experiment structure, runs sandbox scripts,
    and ensures zero secrets or uncommitted temp files.
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RootDir = Split-Path -Parent $ScriptDir

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  Git and GitHub Engineering Lab - Quality and Pre-Commit Check" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# 1. Run Python Verification Utility
Write-Host "`n[Step 1/3] Running Python validation utility..." -ForegroundColor Yellow
python "$ScriptDir/verify_experiment.py" --all
if ($LASTEXITCODE -ne 0) {
    Write-Host "`n[ERROR] Verification utility reported errors." -ForegroundColor Red
    exit 1
}

# 2. Check for Untracked Sandbox Dirs
Write-Host "`n[Step 2/3] Checking for dangling sandbox directories in git status..." -ForegroundColor Yellow
$gitStatus = git status --porcelain
if ($gitStatus -match "sandbox/") {
    Write-Host "[WARNING] Untracked sandbox directory detected. Ensure cleanup scripts are run." -ForegroundColor Yellow
} else {
    Write-Host "  [OK] No dangling sandbox directories found." -ForegroundColor Green
}

# 3. Check for Secret / Key Files
Write-Host "`n[Step 3/3] Checking for sensitive files..." -ForegroundColor Yellow
$sensitiveFiles = Get-ChildItem -Path $RootDir -Recurse -Include *.pem, *.key, *.env.local, id_rsa -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch "\\.git\\" }
if ($sensitiveFiles.Count -gt 0) {
    Write-Host "[ERROR] Sensitive files detected on disk:" -ForegroundColor Red
    $sensitiveFiles | ForEach-Object { Write-Host "  - $($_.FullName)" -ForegroundColor Red }
    exit 1
} else {
    Write-Host "  [OK] No sensitive credentials or key files found." -ForegroundColor Green
}

Write-Host "`n==========================================================" -ForegroundColor Green
Write-Host "  [SUCCESS] All pre-commit and validation checks PASSED!" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
exit 0
