# EXP-16 Setup Script: Repository Disaster Simulation & Recovery
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-16 in $SandboxDir..." -ForegroundColor Cyan

if (Test-Path $SandboxDir) {
    Remove-Item -Path $SandboxDir -Recurse -Force
}

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null
Push-Location $SandboxDir

try {
    git init -b main | Out-Null
    git config user.name "Lead Incident Engineer"
    git config user.email "incident-lead@lab.local"

    # Base commit
    "console.log('App Core Baseline v1.0');" | Set-Content -Path "app.js" -Encoding utf8
    git add app.js
    git commit -m "feat: initial enterprise baseline" | Out-Null

    # Commit 1
    "export const DB_CONFIG = { host: 'db.internal', port: 5432 };" | Set-Content -Path "db.js" -Encoding utf8
    git add db.js
    git commit -m "feat(db): configure database cluster connection" | Out-Null

    # Commit 2
    "CREATE TABLE users (id SERIAL PRIMARY KEY, username VARCHAR(50));" | Set-Content -Path "migration_001.sql" -Encoding utf8
    git add migration_001.sql
    git commit -m "feat(migration): add user schema migration" | Out-Null

    # Create release/2.0 branch with critical patch
    git checkout -b release/2.0 | Out-Null
    "export const RELEASE_FLAGS = { enterpriseMode: true };" | Set-Content -Path "release.flags.json" -Encoding utf8
    git add release.flags.json
    git commit -m "feat(release): enable enterprise flags for v2.0" | Out-Null

    # Return to main and add more commits
    git checkout main | Out-Null
    "export function authMiddleware() { return true; }" | Set-Content -Path "auth.js" -Encoding utf8
    git add auth.js
    git commit -m "feat(auth): implement JWT token verification middleware" | Out-Null

    "CREATE TABLE audits (id SERIAL PRIMARY KEY, action TEXT);" | Set-Content -Path "migration_002.sql" -Encoding utf8
    git add migration_002.sql
    git commit -m "feat(migration): add compliance audit log schema" | Out-Null

    # --- SIMULATE THE DISASTER ---
    # 1. Catastrophic reset: wipes out migration_002, auth.js, migration_001, db.js
    git reset --hard HEAD~4 | Out-Null

    # 2. Accidental deletion of release branch
    git branch -D release/2.0 | Out-Null

    Write-Host "[OK] Sandbox initialized: Disaster simulated (hard reset + branch deletion)." -ForegroundColor Yellow
}
finally {
    Pop-Location
}
