# EXP-14 Setup Script: Git fsck & Object Forensics
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-14 in $SandboxDir..." -ForegroundColor Cyan

if (Test-Path $SandboxDir) {
    Remove-Item -Path $SandboxDir -Recurse -Force
}

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null
Push-Location $SandboxDir

try {
    git init -b main | Out-Null
    git config user.name "Forensic Engineer"
    git config user.email "forensics@lab.local"

    # Base commit
    "console.log('Production System Initialized');" | Set-Content -Path "system.js" -Encoding utf8
    git add system.js
    git commit -m "feat: initial system baseline" | Out-Null

    # 1. Create a staged file, then drop stash to create a dangling blob
    "# Enterprise Architecture Plan`r`n- Microservices architecture`r`n- Event-driven Kafka bus`r`n- PostgreSQL sharding" | Set-Content -Path "architecture.md" -Encoding utf8
    git add architecture.md
    git stash push -m "temp architecture plan" | Out-Null
    git stash drop 'stash@{0}' | Out-Null
    Remove-Item -Path "architecture.md" -Force -ErrorAction SilentlyContinue

    # 2. Create a feature branch, commit, and force-delete branch to create dangling commit
    git checkout -b temp-hotfix | Out-Null
    "export function emergencyPatch() { return 'HOTFIX_APPLIED'; }" | Set-Content -Path "patch.js" -Encoding utf8
    git add patch.js
    git commit -m "fix(security): emergency standalone zero-day patch" | Out-Null
    git checkout main | Out-Null
    git branch -D temp-hotfix | Out-Null

    # Clear reflog for temp-hotfix to simulate expired reflog scenario
    git reflog expire --expire=now --all | Out-Null

    Write-Host "[OK] Sandbox initialized with orphaned blobs and dangling commits ready for fsck forensics." -ForegroundColor Green
}
finally {
    Pop-Location
}
