# EXP-19 Setup Script: Broken Release Recovery
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-19 in $SandboxDir..." -ForegroundColor Cyan

if (Test-Path $SandboxDir) {
    Remove-Item -Path $SandboxDir -Recurse -Force
}

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null
Push-Location $SandboxDir

try {
    git init -b main | Out-Null
    git config user.name "Release Manager"
    git config user.email "release@lab.local"

    # Base commit: v2.0.0 Stable
    '{"version": "2.0.0", "dbTimeoutMs": 5000}' | Set-Content -Path "db.config.json" -Encoding utf8
    "console.log('Server running stable v2.0.0');" | Set-Content -Path "server.js" -Encoding utf8
    git add db.config.json server.js
    git commit -m "feat: stable v2.0.0 release baseline" | Out-Null
    git tag -a v2.0.0 -m "Release v2.0.0: Stable release"

    # Commit 2: Valid Feature
    "console.log('Server with telemetry active');" | Set-Content -Path "server.js" -Encoding utf8
    git commit -am "feat(telemetry): add latency metrics" | Out-Null

    # Commit 3: [DEFECTIVE COMMIT ACCIDENTALLY TAGGED]
    # Broken timeout set to 0ms (causes immediate connection failure)
    '{"version": "2.1.0", "dbTimeoutMs": 0}' | Set-Content -Path "db.config.json" -Encoding utf8
    git commit -am "feat(db): optimize connection pooling" | Out-Null

    # Broken release tag v2.1.0 cut from defective commit
    git tag -a v2.1.0 -m "Release v2.1.0: Defective release with 0ms connection timeout"

    # Commit 4: Continued development on main
    "console.log('Unrelated new development on main');" | Add-Content -Path "server.js" -Encoding utf8
    git commit -am "feat(ui): add dashboard component" | Out-Null

    Write-Host "[OK] Sandbox initialized with defective release tag v2.1.0 ready for recovery." -ForegroundColor Yellow
}
finally {
    Pop-Location
}
