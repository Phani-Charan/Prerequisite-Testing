# EXP-20 Setup Script: Multi-Developer Integration Scenario
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"
$CentralDir = Join-Path $SandboxDir "central.git"
$AliceDir = Join-Path $SandboxDir "alice-repo"
$BobDir = Join-Path $SandboxDir "bob-repo"

Write-Host "Initializing sandbox for EXP-20 in $SandboxDir..." -ForegroundColor Cyan

if (Test-Path $SandboxDir) {
    Remove-Item -Path $SandboxDir -Recurse -Force
}

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null

try {
    # 1. Initialize Central Remote
    git init --bare $CentralDir | Out-Null

    # 2. Initial Setup from Alice
    git clone $CentralDir $AliceDir | Out-Null
    Push-Location $AliceDir
    git config user.name "Alice Engineer"
    git config user.email "alice@lab.local"

    '{"routes": ["/api/v1/health", "/api/v1/status"]}' | Set-Content -Path "routes.json" -Encoding utf8
    "// Central API Server`r`nconst routes = require('./routes.json');`r`nconsole.log('Routes loaded:', routes.routes);" | Set-Content -Path "server.js" -Encoding utf8
    git add routes.json server.js
    git commit -m "feat: initial API baseline" | Out-Null
    git push -u origin master:main | Out-Null
    git checkout -b main | Out-Null
    git push -u origin main | Out-Null
    Pop-Location

    # 3. Clone for Bob
    git clone -b main $CentralDir $BobDir | Out-Null
    Push-Location $BobDir
    git config user.name "Bob Engineer"
    git config user.email "bob@lab.local"
    Pop-Location

    # 4. Alice develops and merges Auth feature to main
    Push-Location $AliceDir
    git checkout -b feat/alice-auth | Out-Null
    '{"routes": ["/api/v1/health", "/api/v1/status", "/api/v1/auth/login"]}' | Set-Content -Path "routes.json" -Encoding utf8
    "// Central API Server with Alice Auth`r`nconst routes = require('./routes.json');`r`nconst authMiddleware = true;`r`nconsole.log('Routes loaded:', routes.routes);" | Set-Content -Path "server.js" -Encoding utf8
    git commit -am "feat(auth): implement user login endpoint and middleware" | Out-Null
    git push -u origin feat/alice-auth | Out-Null
    # Simulate Alice's PR being merged into main on central
    git checkout main | Out-Null
    git merge --no-ff feat/alice-auth -m "merge: pull request #1 from alice (feat/alice-auth)" | Out-Null
    git push origin main | Out-Null
    Pop-Location

    # 5. Bob develops Metrics feature locally (concurrent conflicting work)
    Push-Location $BobDir
    git checkout -b feat/bob-metrics | Out-Null
    '{"routes": ["/api/v1/health", "/api/v1/status", "/api/v1/metrics/prometheus"]}' | Set-Content -Path "routes.json" -Encoding utf8
    "// Central API Server with Bob Metrics`r`nconst routes = require('./routes.json');`r`nconst telemetryMetrics = true;`r`nconsole.log('Routes loaded:', routes.routes);" | Set-Content -Path "server.js" -Encoding utf8
    git commit -am "feat(metrics): implement Prometheus telemetry endpoint" | Out-Null
    Pop-Location

    Write-Host "[OK] Sandbox initialized with conflicting concurrent branches ready for integration." -ForegroundColor Green
}
catch {
    Write-Host "[ERROR] Failed to initialize EXP-20 sandbox: $_" -ForegroundColor Red
}
