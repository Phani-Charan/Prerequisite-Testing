# EXP-11 Setup Script: Detached HEAD & Recovery
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-11 in $SandboxDir..." -ForegroundColor Cyan

if (Test-Path $SandboxDir) {
    Remove-Item -Path $SandboxDir -Recurse -Force
}

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null
Push-Location $SandboxDir

try {
    git init -b main | Out-Null
    git config user.name "Lab Engineer"
    git config user.email "engineer@lab.local"

    # Commit 1
    "console.log('App v1.0');" | Set-Content -Path "app.js" -Encoding utf8
    git add app.js
    git commit -m "feat: release version 1.0 baseline" | Out-Null

    # Commit 2
    "console.log('App v1.1 - Added User Auth');" | Set-Content -Path "app.js" -Encoding utf8
    git add app.js
    git commit -m "feat: implement user authentication" | Out-Null

    # Commit 3
    "console.log('App v1.2 - Added Payment Gateway');" | Set-Content -Path "app.js" -Encoding utf8
    git add app.js
    git commit -m "feat: implement payment gateway" | Out-Null

    Write-Host "[OK] Sandbox initialized with 3 baseline commits ready for detached HEAD exploration." -ForegroundColor Green
}
finally {
    Pop-Location
}
