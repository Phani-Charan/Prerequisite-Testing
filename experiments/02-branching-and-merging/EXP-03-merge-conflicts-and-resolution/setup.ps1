# EXP-03 Setup Script: 3-Way Merge Conflicts & Resolution
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-03 in $SandboxDir..." -ForegroundColor Cyan

if (Test-Path $SandboxDir) {
    Remove-Item -Path $SandboxDir -Recurse -Force
}

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null
Push-Location $SandboxDir

try {
    git init -b main | Out-Null
    git config user.name "Lab Engineer"
    git config user.email "engineer@lab.local"

    # Base commit on main
    "def calculate(a, b):`r`n    # Base operation`r`n    return a + b" | Set-Content -Path "calculator.py" -Encoding utf8
    git add calculator.py
    git commit -m "feat: initial addition calculation" | Out-Null

    # Branch 1: feature/multiply
    git checkout -b feature/multiply | Out-Null
    "def calculate(a, b):`r`n    # Multiplication operation`r`n    return a * b" | Set-Content -Path "calculator.py" -Encoding utf8
    git add calculator.py
    git commit -m "feat: implement multiplication" | Out-Null

    # Branch 2: feature/divide
    git checkout main | Out-Null
    git checkout -b feature/divide | Out-Null
    "def calculate(a, b):`r`n    # Division operation`r`n    return a / b" | Set-Content -Path "calculator.py" -Encoding utf8
    git add calculator.py
    git commit -m "feat: implement division" | Out-Null

    # Merge branch 1 into main
    git checkout main | Out-Null
    git merge feature/multiply | Out-Null

    # Attempt to merge branch 2 into main (triggering conflict)
    git merge feature/divide | Out-Null

    Write-Host "[OK] Sandbox initialized and 3-way merge conflict triggered." -ForegroundColor Green
}
catch {
    # Expected merge conflict exit code
    Write-Host "[OK] Sandbox initialized with expected merge conflict state." -ForegroundColor Green
}
finally {
    Pop-Location
}
