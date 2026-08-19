# EXP-12 Setup Script: Git Tags & Release History
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-12 in $SandboxDir..." -ForegroundColor Cyan

if (Test-Path $SandboxDir) {
    Remove-Item -Path $SandboxDir -Recurse -Force
}

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null
Push-Location $SandboxDir

try {
    git init -b main | Out-Null
    git config user.name "Release Engineer"
    git config user.email "release@lab.local"

    # Base commit on main (v1.0.0)
    "export const VERSION = '1.0.0';" | Set-Content -Path "version.js" -Encoding utf8
    git add version.js
    git commit -m "feat: release version 1.0.0 baseline" | Out-Null

    # Annotated tag v1.0.0
    git tag -a v1.0.0 -m "Release v1.0.0: Initial production release with core API"

    # Commit 2
    "export const CACHE_ENABLED = true;" | Add-Content -Path "version.js" -Encoding utf8
    git add version.js
    git commit -m "feat(cache): implement in-memory response caching" | Out-Null

    # Commit 3
    "export const MEM_LIMIT = '512MB';" | Add-Content -Path "version.js" -Encoding utf8
    git add version.js
    git commit -m "fix(mem): resolve memory leak in background worker" | Out-Null

    # Lightweight tag v1.1.0-snapshot
    git tag v1.1.0-lightweight

    # Commit 4
    "export const BUILD_ID = 'build-104';" | Add-Content -Path "version.js" -Encoding utf8
    git add version.js
    git commit -m "chore(build): update CI build pipeline configuration" | Out-Null

    Write-Host "[OK] Sandbox initialized with release tags and commits ready for inspection." -ForegroundColor Green
}
finally {
    Pop-Location
}
