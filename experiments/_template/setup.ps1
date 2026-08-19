# EXP-XX Setup Script Template
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-XX in $SandboxDir..." -ForegroundColor Cyan

if (Test-Path $SandboxDir) {
    Remove-Item -Path $SandboxDir -Recurse -Force
}

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null
Push-Location $SandboxDir

try {
    git init -b main | Out-Null
    git config user.name "Lab Engineer"
    git config user.email "engineer@lab.local"

    # Base commit
    "console.log('Baseline');" | Set-Content -Path "app.js" -Encoding utf8
    git add app.js
    git commit -m "feat: initial project baseline" | Out-Null

    Write-Host "[OK] Sandbox initialized." -ForegroundColor Green
}
finally {
    Pop-Location
}
