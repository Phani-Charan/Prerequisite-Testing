# EXP-10 Setup Script: Git Worktrees
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"
$HotfixWorktree = Join-Path $CurrentDir "hotfix-worktree"
$FeatureWorktree = Join-Path $CurrentDir "feature-worktree"

Write-Host "Initializing sandbox for EXP-10 in $SandboxDir..." -ForegroundColor Cyan

# Clean up previous runs
if (Test-Path $SandboxDir) { Remove-Item -Path $SandboxDir -Recurse -Force }
if (Test-Path $HotfixWorktree) { Remove-Item -Path $HotfixWorktree -Recurse -Force }
if (Test-Path $FeatureWorktree) { Remove-Item -Path $FeatureWorktree -Recurse -Force }

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null
Push-Location $SandboxDir

try {
    git init -b main | Out-Null
    git config user.name "Lab Engineer"
    git config user.email "engineer@lab.local"

    # Base commit on main
    '{"name": "core-api", "version": "1.0.0"}' | Set-Content -Path "package.json" -Encoding utf8
    "console.log('API Server running on port 8080');" | Set-Content -Path "server.js" -Encoding utf8
    git add package.json server.js
    git commit -m "feat: initial API server baseline" | Out-Null

    # Create branches
    git branch hotfix/critical-patch | Out-Null
    git branch feat/new-api-v2 | Out-Null

    Write-Host "[OK] Sandbox initialized with 2 branches ready for linked worktree operations." -ForegroundColor Green
}
finally {
    Pop-Location
}
