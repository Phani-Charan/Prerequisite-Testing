# Changelog

All notable changes to the **Git & GitHub Engineering Laboratory** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.0.0] - 2026-08-19

### Added
- **Complete 20-Experiment Portfolio & Engineering Laboratory (100% Executed & Verified):**
  - **Milestone 1 (Git Fundamentals):** `EXP-01` (Plumbing & Objects), `EXP-02` (Staging & Three Trees), `EXP-03` (3-Way Merge Conflicts), `EXP-04` (Interactive Rebase), `EXP-05` (Reflog Recovery).
  - **Milestone 2 (Advanced Git):** `EXP-06` (Merge Strategies), `EXP-07` (Reset vs Revert), `EXP-08` (Cherry-Pick), `EXP-09` (Git Stash), `EXP-10` (Git Worktrees).
  - **Milestone 3 (Forensics & Debugging):** `EXP-11` (Detached HEAD), `EXP-12` (Git Tags & Releases), `EXP-13` (Remote Tracking & Divergence), `EXP-14` (fsck & Object Forensics), `EXP-15` (git bisect).
  - **Milestone 4 (Real-World Incidents):** `EXP-16` (Disaster Recovery), `EXP-17` (CI Failure Investigation), `EXP-18` (Secret-Leak Response), `EXP-19` (Broken Release Recovery), `EXP-20` (Multi-Developer Integration).
- **Core Architectural Guides & Interview Prep:**
  - `docs/architecture/git-internals.md` (Plumbing, DAG models, content-addressable storage).
  - `docs/guides/troubleshooting.md` (Incident recovery recipes).
  - `docs/guides/interview-playbook.md` (Technical Git interview questions and real-world scenario breakdowns).
- **Automation & Test Infrastructure:**
  - `scripts/verify_experiment.py` (Validates links, enforces 16-section structure, executes sandboxes).
  - `scripts/run_all_checks.ps1` (Unified local validation runner).
  - Reusable experiment template in `experiments/_template/`.
- **Governance & Security:**
  - GitHub Actions CI (`ci.yml`) and Gitleaks security scanning (`security-scan.yml`).
  - `.editorconfig`, `.markdownlint.json`, production `.gitignore`, MIT `LICENSE`, `SECURITY.md`, `CONTRIBUTING.md`, `CODEOWNERS`, and issue/PR templates.
