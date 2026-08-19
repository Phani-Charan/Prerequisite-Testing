# EXP-09 Setup Script: Git Stash
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-09 in $SandboxDir..." -ForegroundColor Cyan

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
    '{"version": "1.0", "environment": "production"}' | Set-Content -Path "service.config.json" -Encoding utf8
    "def process_job(job_id):`r`n    print(f'Processing {job_id}')" | Set-Content -Path "worker.py" -Encoding utf8
    git add service.config.json worker.py
    git commit -m "feat: initial worker baseline" | Out-Null

    # Create uncommitted WIP changes (tracked + untracked)
    "def process_job(job_id):`r`n    # WIP: adding async task queue logic`r`n    print(f'Async worker processing {job_id}')" | Set-Content -Path "worker.py" -Encoding utf8
    '{"api_key": "EXAMPLE_NOT_A_REAL_SECRET"}' | Set-Content -Path "secrets.local.json" -Encoding utf8

    Write-Host "[OK] Sandbox initialized with dirty working directory and untracked file ready for stash testing." -ForegroundColor Green
}
finally {
    Pop-Location
}
