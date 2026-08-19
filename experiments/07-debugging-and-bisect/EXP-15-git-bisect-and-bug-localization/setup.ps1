# EXP-15 Setup Script: Git bisect & Bug Localization
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-15 in $SandboxDir..." -ForegroundColor Cyan

if (Test-Path $SandboxDir) {
    Remove-Item -Path $SandboxDir -Recurse -Force
}

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null
Push-Location $SandboxDir

try {
    git init -b main | Out-Null
    git config user.name "QA Engineer"
    git config user.email "qa@lab.local"

    # Automated test script that validates calculator output
    $testScript = 'import sys
try:
    import calculator
    result = calculator.calculate(10, 5)
    if result == 15:
        print("[PASS] calculate(10, 5) == 15")
        sys.exit(0)
    else:
        print(f"[FAIL] calculate(10, 5) returned {result}, expected 15")
        sys.exit(1)
except Exception as e:
    print(f"[FAIL] Exception: {e}")
    sys.exit(1)
'
    $testScript | Set-Content -Path "test_calc.py" -Encoding utf8

    # Commit 1: Good Baseline
    "def calculate(a, b):`r`n    return a + b" | Set-Content -Path "calculator.py" -Encoding utf8
    git add calculator.py test_calc.py
    git commit -m "feat: initial calculator baseline (v1.0)" | Out-Null

    # Commit 2: Valid Feature
    "def calculate(a, b):`r`n    # Trim inputs`r`n    return int(a) + int(b)" | Set-Content -Path "calculator.py" -Encoding utf8
    git add calculator.py
    git commit -m "feat: add input sanitization" | Out-Null

    # Commit 3: Valid Feature
    "def calculate(a, b):`r`n    # Trim inputs with typing`r`n    return int(a) + int(b)" | Set-Content -Path "calculator.py" -Encoding utf8
    "export const CONFIG = {'precision': 2};" | Set-Content -Path "config.js" -Encoding utf8
    git add calculator.py config.js
    git commit -m "feat: add config file" | Out-Null

    # Commit 4: [THE BREAKING REGRESSION BUG]
    "def calculate(a, b):`r`n    # Corrupted math logic`r`n    return (int(a) + int(b)) * 0" | Set-Content -Path "calculator.py" -Encoding utf8
    git add calculator.py
    git commit -m "refactor(math): optimize performance of addition engine" | Out-Null

    # Commit 5: Subsequent commit
    "console.log('App logger active');" | Set-Content -Path "logger.js" -Encoding utf8
    git add logger.js
    git commit -m "feat: add logger module" | Out-Null

    # Commit 6: Subsequent commit
    "# Calculator Docs" | Set-Content -Path "DOCS.md" -Encoding utf8
    git add DOCS.md
    git commit -m "docs: add documentation notes" | Out-Null

    # Commit 7: Subsequent commit
    "def cli(): print('CLI ready')" | Set-Content -Path "cli.py" -Encoding utf8
    git add cli.py
    git commit -m "feat: add CLI entrypoint" | Out-Null

    # Commit 8: HEAD (Failing state)
    "export const ENV = 'production';" | Add-Content -Path "config.js" -Encoding utf8
    git add config.js
    git commit -m "chore: finalize production configuration" | Out-Null

    Write-Host "[OK] Sandbox initialized with 8 commits and hidden regression bug ready for git bisect." -ForegroundColor Green
}
finally {
    Pop-Location
}
