# Contributing to the Git & GitHub Engineering Laboratory

Thank you for your interest in contributing to the **Git & GitHub Engineering Laboratory**! This repository is dedicated to practical, reproducible, and verifiable version control engineering.

---

## 🧭 Core Principles & Engineering Standards

1. **Absolute Realism:** Everything documented must correspond to real Git mechanics. We do not fabricate terminal outputs, test results, metrics, or credentials.
2. **Strict Sandboxing:** All experiments must execute in isolated `./sandbox` subdirectories to prevent mutating the primary repository.
3. **No Secrets / Fake Placeholders Only:** Never commit real API keys, passwords, or personal credentials. Always use explicitly fake placeholders such as `EXAMPLE_NOT_A_REAL_SECRET` or `FAKE_KEY_FOR_DOCUMENTATION`.
4. **Learn $\rightarrow$ Break $\rightarrow$ Observe $\rightarrow$ Recover $\rightarrow$ Document $\rightarrow$ Verify:** Every experiment must follow this rigorous 6-step lifecycle.
5. **No History Rewriting on Shared Branches:** Main repository commit history must remain clean, authentic, and intact.

---

## 🛠️ Repository Setup & Local Development

### Prerequisites
- **Git:** `>= 2.40`
- **PowerShell:** Version 5.1+ (Windows) or PowerShell Core 7+ (cross-platform)
- **Python:** Version 3.10+ (used for the validation and test harness)

### Cloning & Running Local Validation
```powershell
# Clone the laboratory
git clone https://github.com/Phani-Charan/Prerequisite-Testing.git
cd Prerequisite-Testing

# Run the complete test suite
python scripts/verify_experiment.py --all

# Or run the PowerShell pre-commit checks
./scripts/run_all_checks.ps1
```

---

## 📁 Experiment Structure & Naming Conventions

Experiments are categorized by domain under `experiments/<category>/`:

```text
experiments/
├── 01-git-fundamentals/
├── 02-branching-and-merging/
├── 03-history-manipulation/
├── 04-disaster-recovery/
├── 04-work-in-progress-and-isolation/
├── 05-tagging-and-releases/
├── 06-remotes-and-collaboration/
├── 07-debugging-and-bisect/
├── 08-ci-cd-and-automation/
├── 09-security-and-compliance/
└── _template/
    ├── README.md
    └── setup.ps1
```

Directory naming format: `EXP-XX-<kebab-case-slug>` (e.g. `EXP-06-merge-strategies`).

---

## 📝 Experiment Documentation Standard

Every experiment `README.md` must include the following standard sections:

1. `# EXP-XX: Title`
2. `**Status:** 🟢 Verified` (or `🟡 In Progress` / `⚪ Planned`)
3. `## Objective`
4. `## Theoretical Background`
5. `## Real-World Scenario`
6. `## The "Break" Scenario`
7. `## Prerequisites`
8. `## Setup`
9. `## Step-by-Step Procedure`
10. `## Commands Executed`
11. `## Expected Result`
12. `## Actual Observed Output` (captured authentic terminal logs)
13. `## Diagnosis`
14. `## Recovery & Resolution`
15. `## Verification`
16. `## Cleanup`
17. `## What I Learned`
18. `## Common Mistakes & Antipatterns`

---

## ⚙️ `setup.ps1` Script Requirements

1. **Isolation:** Always initialize a `./sandbox` directory and push location into it.
2. **Idempotency:** Remove existing `./sandbox` folders before initializing.
3. **No UTF-8 BOM:** On Windows, avoid standard `Set-Content -Encoding utf8` (which writes BOM). Use UTF-8 without BOM or Python helpers to prevent breaking YAML/JSON linters.
4. **Mock Identities:** Set local user config inside the sandbox:
   ```powershell
   git config user.name "Lab Engineer"
   git config user.email "engineer@lab.local"
   ```

---

## 🧪 Validation & PR Submission Process

1. **Copy the Template:**
   ```powershell
   Copy-Item -Path "experiments/_template" -Destination "experiments/<category>/EXP-XX-my-experiment" -Recurse
   ```
2. **Implement & Execute:** Build `setup.ps1`, run the scenario in the sandbox, record actual terminal output, verify recovery, and clean up.
3. **Run Automated Validation:**
   ```powershell
   python scripts/verify_experiment.py --all
   ./scripts/run_all_checks.ps1
   ```
4. **Commit with Conventional Commits:**
   - Format: `feat(exp-xx): add <experiment title>` or `docs(exp-xx): update recovery steps`
5. **Submit a Pull Request:** Use the provided PR template and link any relevant issues.
