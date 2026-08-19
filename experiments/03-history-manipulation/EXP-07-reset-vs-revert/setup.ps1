# EXP-07 Setup Script: Reset vs Revert
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-07 in $SandboxDir..." -ForegroundColor Cyan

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
    "export const APP_NAME = 'PaymentApp';" | Set-Content -Path "app.js" -Encoding utf8
    git add app.js
    git commit -m "feat: initial app baseline" | Out-Null

    # Good commit
    "export const STRIPE_KEY = 'FAKE_KEY_FOR_DOCUMENTATION';" | Add-Content -Path "app.js" -Encoding utf8
    git add app.js
    git commit -m "feat(payment): add stripe integration" | Out-Null

    # Flawed commit (for reset/revert testing)
    "export const CRYPTO_KEY = 'UNSTABLE_KEY_EXAMPLE_NOT_REAL';" | Add-Content -Path "app.js" -Encoding utf8
    git add app.js
    git commit -m "feat(crypto): add unstable crypto payment" | Out-Null

    # Branch for merge revert testing
    git checkout -b feat/buggy-integration | Out-Null
    "export function buggyFeature() { throw new Error('critical crash'); }" | Set-Content -Path "buggy.js" -Encoding utf8
    git add buggy.js
    git commit -m "feat(experimental): add buggy integration module" | Out-Null

    git checkout main | Out-Null
    git merge --no-ff -m "merge: integrate buggy feature branch" feat/buggy-integration | Out-Null

    Write-Host "[OK] Sandbox initialized with sequential commits and merge node ready for reset vs revert testing." -ForegroundColor Green
}
finally {
    Pop-Location
}
