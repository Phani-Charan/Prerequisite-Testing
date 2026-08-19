# EXP-18 Setup Script: Secret-Leak Incident Response
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-18 in $SandboxDir..." -ForegroundColor Cyan

if (Test-Path $SandboxDir) {
    Remove-Item -Path $SandboxDir -Recurse -Force
}

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null
Push-Location $SandboxDir

try {
    git init -b main | Out-Null
    git config user.name "Security Officer"
    git config user.email "security@lab.local"

    # Base commit 1
    "console.log('App Initialized');" | Set-Content -Path "app.js" -Encoding utf8
    git add app.js
    git commit -m "feat: initial project baseline" | Out-Null

    # Commit 2: ACCIDENTAL SECRET COMMITTED (Unmistakably fake educational value)
    "PAYMENT_GATEWAY_KEY=FAKE_DEMO_SECRET_NOT_REAL" | Set-Content -Path "secrets.env" -Encoding utf8
    "const apiKey = 'FAKE_DEMO_SECRET_NOT_REAL';`r`nconsole.log('Connecting...');" | Set-Content -Path "app.js" -Encoding utf8
    git add secrets.env app.js
    git commit -m "feat(auth): integrate payment client with embedded credentials" | Out-Null

    # Commit 3: Subsequent work
    "console.log('Routing layer active');" | Add-Content -Path "app.js" -Encoding utf8
    git add app.js
    git commit -m "feat(routes): implement core HTTP route handlers" | Out-Null

    Write-Host "[OK] Sandbox initialized with fake secret embedded in historical commits." -ForegroundColor Yellow
}
finally {
    Pop-Location
}
