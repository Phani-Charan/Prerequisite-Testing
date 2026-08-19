# EXP-08 Setup Script: Cherry-pick
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-08 in $SandboxDir..." -ForegroundColor Cyan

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
    "def validate_token(token):`r`n    return len(token) > 0" | Set-Content -Path "auth.py" -Encoding utf8
    git add auth.py
    git commit -m "feat: initial auth baseline v1.0.0" | Out-Null

    # Create stable maintenance branch
    git checkout -b release/1.0.x | Out-Null

    # Create experimental development branch off main
    git checkout main | Out-Null
    git checkout -b feat/experimental-v2 | Out-Null

    # Commit 1: Unrelated breaking v2 feature
    "def v2_engine():`r`n    return 'v2.0-beta'" | Set-Content -Path "v2.py" -Encoding utf8
    git add v2.py
    git commit -m "feat(v2): add new v2 architecture" | Out-Null

    # Commit 2: Critical security bugfix (To be cherry-picked)
    "def validate_token(token):`r`n    # SECURITY PATCH: prevent empty or non-string tokens`r`n    if not isinstance(token, str):`r`n        return False`r`n    return len(token) >= 32" | Set-Content -Path "auth.py" -Encoding utf8
    git add auth.py
    git commit -m "fix(security): patch critical auth validation vulnerability" | Out-Null

    # Commit 3: Another experimental feature
    "def theme_engine():`r`n    return 'dark-mode'" | Set-Content -Path "theme.py" -Encoding utf8
    git add theme.py
    git commit -m "feat(v2): add new UI theme engine" | Out-Null

    git checkout release/1.0.x | Out-Null
    Write-Host "[OK] Sandbox initialized with release and experimental branches ready for cherry-picking." -ForegroundColor Green
}
finally {
    Pop-Location
}
