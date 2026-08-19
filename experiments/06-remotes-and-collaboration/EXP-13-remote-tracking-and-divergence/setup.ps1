# EXP-13 Setup Script: Remote Tracking & Divergence
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"
$RemoteDir = Join-Path $SandboxDir "remote.git"
$Dev1Dir = Join-Path $SandboxDir "local-dev-1"
$Dev2Dir = Join-Path $SandboxDir "local-dev-2"

Write-Host "Initializing sandbox for EXP-13 in $SandboxDir..." -ForegroundColor Cyan

if (Test-Path $SandboxDir) {
    Remove-Item -Path $SandboxDir -Recurse -Force
}

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null

try {
    # 1. Initialize Bare Remote Repository
    git init --bare $RemoteDir | Out-Null

    # 2. Clone Dev-1, configure and make initial push
    git clone $RemoteDir $Dev1Dir | Out-Null
    Push-Location $Dev1Dir
    git config user.name "Developer One"
    git config user.email "dev1@lab.local"
    "console.log('App Core Baseline');" | Set-Content -Path "index.js" -Encoding utf8
    git add index.js
    git commit -m "feat: initial remote repository baseline" | Out-Null
    git push -u origin master:main | Out-Null
    git checkout -b main | Out-Null
    git push -u origin main | Out-Null
    Pop-Location

    # 3. Clone Dev-2 from the remote
    git clone -b main $RemoteDir $Dev2Dir | Out-Null
    Push-Location $Dev2Dir
    git config user.name "Developer Two"
    git config user.email "dev2@lab.local"
    Pop-Location

    # 4. Dev-1 makes a commit and pushes to remote
    Push-Location $Dev1Dir
    "export function auth() { return 'dev1-auth'; }" | Set-Content -Path "auth.js" -Encoding utf8
    git add auth.js
    git commit -m "feat(auth): add dev1 remote auth service" | Out-Null
    git push origin main | Out-Null
    Pop-Location

    # 5. Dev-2 makes a local commit without pulling (creating divergence)
    Push-Location $Dev2Dir
    "export function logging() { return 'dev2-logger'; }" | Set-Content -Path "logger.js" -Encoding utf8
    git add logger.js
    git commit -m "feat(logger): add dev2 local logger utility" | Out-Null
    Pop-Location

    Write-Host "[OK] Sandbox initialized with diverged remote and local developer repositories." -ForegroundColor Green
}
catch {
    Write-Host "[ERROR] Failed to initialize EXP-13 sandbox: $_" -ForegroundColor Red
}
