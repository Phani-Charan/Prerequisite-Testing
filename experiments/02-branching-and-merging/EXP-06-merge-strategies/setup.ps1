# EXP-06 Setup Script: Merge Strategies
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-06 in $SandboxDir..." -ForegroundColor Cyan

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
    "console.log('Core system v1.0');" | Set-Content -Path "system.js" -Encoding utf8
    git add system.js
    git commit -m "feat: initial core system baseline" | Out-Null

    # Branch 1: Feature A (for fast-forward)
    git checkout -b feat/feature-a | Out-Null
    "console.log('Feature A step 1');" | Add-Content -Path "system.js" -Encoding utf8
    git add system.js
    git commit -m "feat(a): implement feature a step 1" | Out-Null
    "console.log('Feature A complete');" | Add-Content -Path "system.js" -Encoding utf8
    git add system.js
    git commit -m "feat(a): complete feature a" | Out-Null

    # Branch 2: Feature B (for --no-ff merge)
    git checkout main | Out-Null
    git checkout -b feat/feature-b | Out-Null
    "export function auth() { return true; }" | Set-Content -Path "auth.js" -Encoding utf8
    git add auth.js
    git commit -m "feat(b): add auth module" | Out-Null
    "export function session() { return 'active'; }" | Set-Content -Path "auth.js" -Encoding utf8
    git add auth.js
    git commit -m "feat(b): add session handler" | Out-Null

    # Branch 3: Feature C (for squash merge)
    git checkout main | Out-Null
    git checkout -b feat/feature-c | Out-Null
    "export function metrics() { return { cpu: 12 }; }" | Set-Content -Path "metrics.js" -Encoding utf8
    git add metrics.js
    git commit -m "feat(c): add metrics scaffold" | Out-Null
    "export function metrics() { return { cpu: 12, mem: 45 }; }" | Set-Content -Path "metrics.js" -Encoding utf8
    git add metrics.js
    git commit -m "feat(c): complete metrics collection" | Out-Null

    git checkout main | Out-Null
    Write-Host "[OK] Sandbox initialized with 3 feature branches ready for merge strategy testing." -ForegroundColor Green
}
finally {
    Pop-Location
}
