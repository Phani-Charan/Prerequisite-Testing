# EXP-17: CI Failure Investigation & Recovery

**Status:** 🟢 Verified  
**Category:** CI/CD & Automation  
**Complexity:** Intermediate  

---

## Objective
Investigate and resolve a broken Continuous Integration (CI) build by diagnosing multi-stage automated failure logs (JSON schema validation errors, Python syntax errors, and broken test assertions), locally reproducing the defects, implementing root-cause fixes, and verifying pipeline recovery before pushing.

---

## Theoretical Background
Continuous Integration (CI) systems execute automated pipelines on pull requests to enforce quality gates:
- **Linting & Validation:** Schema parsers and linters verify that configuration files (`config.json`, YAML) and source code follow grammatical rules.
- **Compilation / Syntax Checking:** Compilers (`py_compile`, `tsc`, `gcc`) ensure that all source files parse without syntax errors before runtime.
- **Unit Testing:** Test runners execute assertions against core business logic.
- When CI fails, engineers must resist "blind guessing" or "push-and-pray" iteration. The professional workflow is:
  1. Pull or checkout the failing branch.
  2. Inspect the raw CI log output.
  3. Reproduce the exact stage failure locally.
  4. Implement the fix and verify all stages pass with exit code 0.
  5. Commit with an atomic commit message.

---

## Real-World Scenario
A developer submits a pull request on branch `feat/payment-processor` adding retry logic. The automated GitHub Actions CI workflow turns red. The team requires a clean green pipeline before code review can proceed.

---

## The "Break" Scenario
The developer committed an invalid trailing comma in `config.json` (breaking strict JSON parsers) and left an unclosed parenthesis in `service.py` on line 3, causing the CI pipeline runner to fail with exit code 1.

---

## Prerequisites
- Git `>= 2.40`
- Python 3.x
- PowerShell on Windows or Bash on Linux/macOS

---

## Setup
```powershell
./setup.ps1
cd sandbox
```

---

## Step-by-Step Procedure
1. Initialize the sandbox repository and checkout `feat/payment-processor`.
2. Run the automated CI pipeline locally: `python ci_runner.py`.
3. Inspect the failure output and note the exit code ($1$).
4. Diagnose Stage 1: `config.json` failed JSON decoding due to a trailing comma after `"retries": 3,`.
5. Fix `config.json` by removing the trailing comma.
6. Diagnose Stage 2: `service.py` failed compilation due to unclosed parenthesis on `return int(amount * 1.0`.
7. Fix `service.py` by closing the parenthesis.
8. Re-run `python ci_runner.py` to verify that all 3 stages pass and exit code is 0.
9. Commit the fixes using conventional commit formatting: `git commit -am "fix(ci): correct trailing comma in config and syntax error in payment service"`.

---

## Commands Executed
```bash
# 1. Reproduce CI pipeline failure locally
python ci_runner.py

# 2. Fix JSON schema syntax error in config.json
# [Remove trailing comma]

# 3. Fix Python syntax error in service.py
# [Close parenthesis]

# 4. Re-run CI pipeline to verify green status
python ci_runner.py

# 5. Commit fix to feature branch
git commit -am "fix(ci): correct trailing comma in config and syntax error in payment service"
git log --oneline -n 2
```

---

## Expected Result
- Initial run of `ci_runner.py` exits with status code 1 and emits clear error messages for Stage 1, Stage 2, and Stage 3.
- After fixing `config.json` and `service.py`, `ci_runner.py` exits with code 0 and emits `[CI STATUS: PASSED]`.
- Feature branch is ready for clean PR merge.

---

## Actual Observed Output
```text
=== 1. REPRODUCE CI PIPELINE FAILURE ON BRANCH ===
=== RUNNING AUTOMATED CI PIPELINE ===
[Stage 1/3] Validating configuration schema...
  [FAIL] config.json validation error: Expecting property name enclosed in double quotes: line 1 column 58 (char 57)
[Stage 2/3] Validating Python syntax...
  [FAIL] service.py syntax error:   File "service.py", line 3
    return int(amount * 1.0
              ^
SyntaxError: '(' was never closed

[Stage 3/3] Running unit tests...
  [FAIL] Unit test execution exception: '(' was never closed (service.py, line 3)

[CI STATUS: FAILED] Pipeline completed with 3 error(s).
CI Exit Code: 1

=== 2. FIX CONFIG SCHEMA ERROR (Remove trailing comma) ===

=== 3. FIX SERVICE SYNTAX ERROR (Close parenthesis) ===

=== 4. RE-RUN CI PIPELINE (VERIFY GREEN) ===
=== RUNNING AUTOMATED CI PIPELINE ===
[Stage 1/3] Validating configuration schema...
  [PASS] config.json is valid JSON.
[Stage 2/3] Validating Python syntax...
  [PASS] service.py syntax check passed.
[Stage 3/3] Running unit tests...
  [PASS] process_payment(100) == 100

[CI STATUS: PASSED] All pipeline stages succeeded.
CI Exit Code: 0

=== 5. COMMIT RESOLUTION ON FEATURE BRANCH ===
[feat/payment-processor fd95868] fix(ci): correct trailing comma in config and syntax error in payment service
 2 files changed, 3 insertions(+), 3 deletions(-)
fd95868 fix(ci): correct trailing comma in config and syntax error in payment service
5fd1f83 feat(payments): upgrade payment processor with retry logic
```

---

## Diagnosis
The CI pipeline broke because modern automated CI runners enforce strict parsing (such as standard RFC 8259 JSON parsing which disallows trailing commas) and Python bytecode compilation prior to unit test execution. The unclosed parenthesis also caused downstream test runner imports to fail.

---

## Recovery & Resolution
- Remedied `config.json` syntax to conform to strict JSON standards.
- Corrected syntax in `service.py` to allow valid compilation and execution.
- Executed the full CI suite locally before committing to guarantee green status on the remote runner.

---

## Verification
- `python ci_runner.py` executed successfully with exit code 0.
- All 3 stages (Config Schema, Syntax Check, Functional Tests) reported `[PASS]`.
- Feature branch history reflects an atomic bugfix commit.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```

---

## What I Learned
- Always run linters and local test runners prior to pushing code to avoid wasting CI server minutes and polluting commit logs with "fix typo" iterations.
- Analyzing multi-stage CI logs hierarchically (Schema $ightarrow$ Build/Syntax $ightarrow$ Tests) pinpoints root causes immediately.

---

## Common Mistakes & Antipatterns
- **Pushing incremental guesses directly to GitHub:** Creates messy commit trails ("try fix 1", "try fix 2") instead of reproducing and verifying locally.
- **Disabling failing CI checks or linters to make the build green:** Defeats the security and quality purpose of automated CI gates.
