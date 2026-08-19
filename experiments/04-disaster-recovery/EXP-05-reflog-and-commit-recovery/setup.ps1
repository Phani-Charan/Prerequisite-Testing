# EXP-05 Setup Script: Git Reflog & Lost Commit Recovery
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-05 in $SandboxDir..." -ForegroundColor Cyan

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
    "def connect_db():`r`n    return 'Connected to SQLite'" | Set-Content -Path "database.py" -Encoding utf8
    git add database.py
    git commit -m "feat: initial database connection baseline" | Out-Null

    # Commit 1
    "def connect_db():`r`n    return 'Connected to SQLite'`r`n`r`ndef pool_connections():`r`n    return {'pool_size': 10}" | Set-Content -Path "database.py" -Encoding utf8
    git add database.py
    git commit -m "feat(db): add connection pooling" | Out-Null

    # Commit 2
    "def connect_db():`r`n    return 'Connected to SQLite'`r`n`r`ndef pool_connections():`r`n    return {'pool_size': 10}`r`n`r`ndef retry_transaction(fn):`r`n    pass" | Set-Content -Path "database.py" -Encoding utf8
    git add database.py
    git commit -m "feat(db): add transaction retry mechanism" | Out-Null

    # Commit 3
    "def connect_db():`r`n    return 'Connected to SQLite'`r`n`r`ndef pool_connections():`r`n    return {'pool_size': 10}`r`n`r`ndef retry_transaction(fn):`r`n    pass`r`n`r`ndef health_check():`r`n    return 'DB_HEALTHY'" | Set-Content -Path "database.py" -Encoding utf8
    git add database.py
    git commit -m "feat(db): implement automated health check query" | Out-Null

    Write-Host "[OK] Sandbox initialized with 4 commits ready for disaster recovery simulation." -ForegroundColor Green
}
finally {
    Pop-Location
}
