# EXP-17 Setup Script: CI Failure Investigation & Recovery
$ErrorActionPreference = "Stop"
$CurrentDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SandboxDir = Join-Path $CurrentDir "sandbox"

Write-Host "Initializing sandbox for EXP-17 in $SandboxDir..." -ForegroundColor Cyan

if (Test-Path $SandboxDir) {
    Remove-Item -Path $SandboxDir -Recurse -Force
}

New-Item -ItemType Directory -Path $SandboxDir -Force | Out-Null
Push-Location $SandboxDir

try {
    git init -b main | Out-Null
    git config user.name "CI Engineer"
    git config user.email "ci@lab.local"

    # Automated CI runner script (simulates GitHub Actions pipeline)
    $ciRunner = 'import sys
import json
import py_compile

print("=== RUNNING AUTOMATED CI PIPELINE ===")
errors = 0

# Stage 1: Validate config.json
print("[Stage 1/3] Validating configuration schema...")
try:
    with open("config.json", "r", encoding="utf-8-sig") as f:
        cfg = json.load(f)
    print("  [PASS] config.json is valid JSON.")
except Exception as e:
    print(f"  [FAIL] config.json validation error: {e}")
    errors += 1

# Stage 2: Syntax validation
print("[Stage 2/3] Validating Python syntax...")
try:
    py_compile.compile("service.py", doraise=True)
    print("  [PASS] service.py syntax check passed.")
except Exception as e:
    print(f"  [FAIL] service.py syntax error: {e}")
    errors += 1

# Stage 3: Functional unit tests
print("[Stage 3/3] Running unit tests...")
try:
    import service
    res = service.process_payment(100)
    if res == 100:
        print("  [PASS] process_payment(100) == 100")
    else:
        print(f"  [FAIL] process_payment returned {res}, expected 100")
        errors += 1
except Exception as e:
    print(f"  [FAIL] Unit test execution exception: {e}")
    errors += 1

if errors > 0:
    print(f"\n[CI STATUS: FAILED] Pipeline completed with {errors} error(s).")
    sys.exit(1)
else:
    print("\n[CI STATUS: PASSED] All pipeline stages succeeded.")
    sys.exit(0)
'
    $ciRunner | Set-Content -Path "ci_runner.py" -Encoding utf8

    # Base commit on main (working baseline)
    '{"service": "payments", "version": "1.0.0"}' | Set-Content -Path "config.json" -Encoding utf8
    "def process_payment(amount):`r`n    return amount" | Set-Content -Path "service.py" -Encoding utf8
    "__pycache__/" | Set-Content -Path ".gitignore" -Encoding utf8
    git add ci_runner.py config.json service.py .gitignore
    git commit -m "feat: initial working CI baseline" | Out-Null

    # Create feature branch with broken changes (simulating PR that broke CI)
    git checkout -b feat/payment-processor | Out-Null
    # Broken config (trailing comma / invalid JSON)
    '{"service": "payments", "version": "1.1.0", "retries": 3,}' | Set-Content -Path "config.json" -Encoding utf8
    # Broken service code (syntax error: missing closing parenthesis)
    "def process_payment(amount):`r`n    # Syntax error`r`n    return int(amount * 1.0" | Set-Content -Path "service.py" -Encoding utf8
    git add config.json service.py
    git commit -m "feat(payments): upgrade payment processor with retry logic" | Out-Null

    Write-Host "[OK] Sandbox initialized with failing CI pipeline on feat/payment-processor." -ForegroundColor Yellow
}
finally {
    Pop-Location
}
