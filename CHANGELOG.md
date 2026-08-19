# Changelog

All notable changes to the **Git & GitHub Engineering Laboratory** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [0.4.0] - 2026-08-19

### Added
- **Verified Experiments (Milestone 4 — Real-World Engineering Incidents — 100% Executed & Verified):**
  - `EXP-16`: Repository Disaster Simulation & Full Recovery (🟢 Verified)
  - `EXP-17`: CI Failure Investigation & Recovery (🟢 Verified)
  - `EXP-18`: Secret-Leak Incident Response (🟢 Verified)
  - `EXP-19`: Broken Release Recovery (Tag Mispointing & Hotfix) (🟢 Verified)
  - `EXP-20`: Multi-Developer Integration Scenario (🟢 Verified)

---

## [0.3.0] - 2026-08-19

### Added
- **Verified Experiments (Milestone 3 — Forensics & Recovery — 100% Executed & Verified):**
  - `EXP-11`: Detached HEAD State & Headless Commit Rescue (🟢 Verified)
  - `EXP-12`: Git Tags & Release History (Lightweight vs Annotated) (🟢 Verified)
  - `EXP-13`: Remote Tracking & Branch Divergence (🟢 Verified)
  - `EXP-14`: Git fsck & Object Forensics (Dangling Objects) (🟢 Verified)
  - `EXP-15`: Git bisect & Automated Bug Localization (🟢 Verified)

---

## [0.2.0] - 2026-08-19

### Added
- **Verified Experiments (Milestone 2 — Advanced History & Isolation — 100% Executed & Verified):**
  - `EXP-06`: Merge Strategies (Fast-Forward, --no-ff, Squash) (🟢 Verified)
  - `EXP-07`: Reset vs Revert (Soft, Mixed, Hard & Merge Reverts) (🟢 Verified)
  - `EXP-08`: Cherry-Pick (Selective Porting & Ranges) (🟢 Verified)
  - `EXP-09`: Git Stash (Untracked Files & Stash Branches) (🟢 Verified)
  - `EXP-10`: Git Worktrees (Concurrent Multi-Branch Development) (🟢 Verified)

---

## [0.1.0] - 2026-08-19

### Added
- **Repository Architecture & Governance:**
  - Initialized repository with `.editorconfig`, `.markdownlint.json`, and production `.gitignore`.
  - Added MIT `LICENSE`, `SECURITY.md`, `CONTRIBUTING.md`, and `CHANGELOG.md`.
  - Added GitHub Issue templates (`bug_report.md`, `experiment_proposal.md`, `documentation_improvement.md`).
  - Added GitHub Pull Request template (`PULL_REQUEST_TEMPLATE.md`), `CODEOWNERS`, and `dependabot.yml`.
  - Added GitHub Actions workflows for continuous integration (`ci.yml`) and secret scanning (`security-scan.yml`).
- **Core Documentation & Guides:**
  - Authored comprehensive `README.md` with experiment index, lifecycle definitions, and verification matrix.
  - Authored `docs/architecture/git-internals.md` (Plumbing, DAG models, content-addressable storage).
  - Authored `docs/guides/troubleshooting.md` (Forensic recovery recipes).
- **Automation Tooling:**
  - Created `scripts/run_all_checks.ps1` for local pre-commit validation.
  - Created `scripts/verify_experiment.py` for automated sandbox test execution.
- **Verified Experiments (Milestone 1 — Fundamentals — 100% Executed & Verified):**
  - `EXP-01`: Git Plumbing & Object Database Internals (🟢 Verified)
  - `EXP-02`: Staging Area, Commits & The Three Trees Model (🟢 Verified)
  - `EXP-03`: 3-Way Merge Conflicts & Resolution Mechanics (🟢 Verified)
  - `EXP-04`: Interactive Rebase & Commit Hygiene (🟢 Verified)
  - `EXP-05`: Git Reflog & Emergency Recovery of Lost Commits (🟢 Verified)
