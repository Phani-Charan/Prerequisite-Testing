# EXP-04 Setup Script: Interactive Rebase & Commit Hygiene
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-04 in $SandboxDir..." -ForegroundColor Cyan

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
    "def init_service():`r`n    return {'status': 'ok'}" | Set-Content -Path "service.py" -Encoding utf8
    git add service.py
    git commit -m "feat: initial service baseline" | Out-Null

    # Checkout feature branch
    git checkout -b feat/auth-service | Out-Null

    # Commit 1: Auth scaffold
    "def init_service():`r`n    return {'status': 'ok'}`r`n`r`ndef login_user_typo(u, p):`r`n    pass" | Set-Content -Path "service.py" -Encoding utf8
    git add service.py
    git commit -m "feat(auth): add login scaffold" | Out-Null

    # Commit 2: Fix typo
    "def init_service():`r`n    return {'status': 'ok'}`r`n`r`ndef login_user(u, p):`r`n    pass" | Set-Content -Path "service.py" -Encoding utf8
    git add service.py
    git commit -m "fix: typo in function name" | Out-Null

    # Commit 3: WIP debug logging (to be dropped)
    "def init_service():`r`n    return {'status': 'ok'}`r`n`r`ndef login_user(u, p):`r`n    print('DEBUG: checking user')`r`n    pass" | Set-Content -Path "service.py" -Encoding utf8
    git add service.py
    git commit -m "wip: temporary debug print" | Out-Null

    # Commit 4: Complete auth logic
    "def init_service():`r`n    return {'status': 'ok'}`r`n`r`ndef login_user(u, p):`r`n    return {'token': 'DEMO_TOKEN_NOT_REAL'}" | Set-Content -Path "service.py" -Encoding utf8
    git add service.py
    git commit -m "feat(auth): complete token validation logic" | Out-Null

    Write-Host "[OK] Sandbox initialized with 4 messy commits ready for interactive rebase." -ForegroundColor Green
}
finally {
    Pop-Location
}
