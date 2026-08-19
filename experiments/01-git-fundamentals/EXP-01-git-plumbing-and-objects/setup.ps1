# EXP-01 Setup Script: Git Plumbing & Object Database
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-01 in $SandboxDir..." -ForegroundColor Cyan

if (Test-Path $SandboxDir) {
    Remove-Item -Path $SandboxDir -Recurse -Force
}

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null
Push-Location $SandboxDir

try {
    git init -b main | Out-Null
    git config user.name "Lab Engineer"
    git config user.email "engineer@lab.local"
    "Hello, Git Plumbing!" | Set-Content -Path "hello.txt" -Encoding utf8
    Write-Host "[OK] Sandbox initialized successfully." -ForegroundColor Green
}
finally {
    Pop-Location
}
