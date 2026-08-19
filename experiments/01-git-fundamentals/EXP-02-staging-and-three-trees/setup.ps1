# EXP-02 Setup Script: Staging Area & The Three Trees Model
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-02 in $SandboxDir..." -ForegroundColor Cyan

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
    "def main():`r`n    print('Version 1.0')" | Set-Content -Path "app.py" -Encoding utf8
    git add app.py
    git commit -m "feat: initial app baseline" | Out-Null

    # Stage a change (Staging Index updated)
    "def main():`r`n    print('Version 1.1 - Staged Change')" | Set-Content -Path "app.py" -Encoding utf8
    git add app.py

    # Add further unstaged changes (Working Tree updated)
    "def main():`r`n    print('Version 1.1 - Staged Change')`r`n    print('Unstaged addition')" | Set-Content -Path "app.py" -Encoding utf8

    Write-Host "[OK] Sandbox initialized with concurrent staged and unstaged modifications." -ForegroundColor Green
}
finally {
    Pop-Location
}
