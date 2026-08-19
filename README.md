# 🔬 Git & GitHub Engineering Laboratory

> **A hands-on, reproducible engineering laboratory and portfolio demonstrating real-world version control architecture, Git internals, branching strategies, CI/CD automation, security incident response, and forensic disaster recovery.**

---

## ⚡ Problem & Solution

### The Problem
Most Git tutorials present superficial command cheat-sheets (`git add`, `git commit`, `git push`) in sterile environments where nothing goes wrong. When real-world production incidents occur—such as catastrophic hard resets, diverged upstream branches, merge conflicts, leaked secrets, or broken releases—engineers are left without practical disaster recovery skills or an understanding of Git's underlying data structures.

### The Solution
The **Git & GitHub Engineering Laboratory** bridges the gap between basic usage and senior version control engineering. Every concept is explored through a disciplined, reproducible experimental loop in isolated sandboxes:

$$\text{Learn} \longrightarrow \text{Break} \longrightarrow \text{Observe} \longrightarrow \text{Recover} \longrightarrow \text{Document} \longrightarrow \text{Verify}$$

---

## 🌟 What Sets This Lab Apart

| Feature | Standard Git Tutorials | Git & GitHub Engineering Lab |
| :--- | :--- | :--- |
| **Learning Methodology** | Passive reading / memorization | Active, intentional breakage and forensic recovery |
| **Object Model Internals** | Abstract diagrams | Direct plumbing inspection (`hash-object`, `cat-file`, `write-tree`) |
| **Disaster Recovery** | "Delete and re-clone" | Real forensics via `git reflog`, `git fsck --lost-found`, and DAG reconstruction |
| **Verification & Credibility** | Theoretical outputs | 100% physically executed with authentic terminal logs captured |
| **Security & Compliance** | Not covered | Incident response for leaked secrets, history rewriting & object pruning |
| **Automation & CI/CD** | Basic status badges | Full automated validation harness, schema linting, and secret detection |

---

## 📊 Master Experiment Dashboard (EXP-01 through EXP-20)

| ID | Category | Experiment & Topic | Difficulty | Main Git Skill | Status |
| :---: | :--- | :--- | :---: | :--- | :---: |
| **EXP-01** | Fundamentals | [Plumbing & Object Database Internals](experiments/01-git-fundamentals/EXP-01-git-plumbing-and-objects/README.md) | Intermediate | `hash-object`, `cat-file`, `write-tree`, `commit-tree` | 🟢 Verified |
| **EXP-02** | Fundamentals | [Staging Area & Three Trees Model](experiments/01-git-fundamentals/EXP-02-staging-and-three-trees/README.md) | Beginner | `diff`, `diff --cached`, `add -p`, `restore --staged` | 🟢 Verified |
| **EXP-03** | Branching | [3-Way Merge Conflicts & Resolution](experiments/02-branching-and-merging/EXP-03-merge-conflicts-and-resolution/README.md) | Intermediate | `merge`, `merge-base`, `checkout --ours/--theirs` | 🟢 Verified |
| **EXP-04** | History | [Interactive Rebase & Commit Hygiene](experiments/03-history-manipulation/EXP-04-interactive-rebase-and-hygiene/README.md) | Intermediate | `rebase -i`, `squash`, `fixup`, `reword`, `drop` | 🟢 Verified |
| **EXP-05** | Forensics | [Git Reflog & Lost Commit Recovery](experiments/04-disaster-recovery/EXP-05-reflog-and-commit-recovery/README.md) | Advanced | `reflog`, `reset --hard`, `branch <name> HEAD@{n}` | 🟢 Verified |
| **EXP-06** | Branching | [Merge Strategies (Fast-Forward, --no-ff, Squash)](experiments/02-branching-and-merging/EXP-06-merge-strategies/README.md) | Intermediate | `merge`, `merge --no-ff`, `merge --squash` | 🟢 Verified |
| **EXP-07** | History | [Reset vs Revert (Soft, Mixed, Hard & Merge Reverts)](experiments/03-history-manipulation/EXP-07-reset-vs-revert/README.md) | Intermediate | `reset --soft/--mixed/--hard`, `revert -m 1` | 🟢 Verified |
| **EXP-08** | History | [Cherry-Pick (Selective Porting & Ranges)](experiments/03-history-manipulation/EXP-08-cherry-pick/README.md) | Intermediate | `cherry-pick -x`, `cherry-pick A..B`, `--abort` | 🟢 Verified |
| **EXP-09** | Isolation | [Git Stash (Untracked Files & Stash Branches)](experiments/04-work-in-progress-and-isolation/EXP-09-git-stash/README.md) | Intermediate | `stash push -u`, `stash show -p`, `stash branch` | 🟢 Verified |
| **EXP-10** | Isolation | [Git Worktrees (Concurrent Multi-Branch Development)](experiments/04-work-in-progress-and-isolation/EXP-10-git-worktrees/README.md) | Advanced | `worktree add`, `worktree list`, `worktree prune` | 🟢 Verified |
| **EXP-11** | Fundamentals | [Detached HEAD State & Headless Commit Rescue](experiments/01-git-fundamentals/EXP-11-detached-head-and-recovery/README.md) | Intermediate | `checkout <sha>`, `HEAD`, `branch <name> HEAD@{n}` | 🟢 Verified |
| **EXP-12** | Releases | [Git Tags & Release History (Lightweight vs Annotated)](experiments/05-tagging-and-releases/EXP-12-git-tags-and-releases/README.md) | Intermediate | `tag -a`, `cat-file -t`, `describe --tags` | 🟢 Verified |
| **EXP-13** | Remotes | [Remote Tracking & Branch Divergence](experiments/06-remotes-and-collaboration/EXP-13-remote-tracking-and-divergence/README.md) | Intermediate | `remote -v`, `fetch`, `pull --rebase`, `main..origin/main` | 🟢 Verified |
| **EXP-14** | Forensics | [Git fsck & Object Forensics (Dangling Objects)](experiments/04-disaster-recovery/EXP-14-git-fsck-and-object-forensics/README.md) | Advanced | `fsck --lost-found`, `cat-file -p`, `checkout <sha> -- <file>` | 🟢 Verified |
| **EXP-15** | Debugging | [Git bisect & Automated Bug Localization](experiments/07-debugging-and-bisect/EXP-15-git-bisect-and-bug-localization/README.md) | Advanced | `bisect start/bad/good`, `bisect run`, `bisect reset` | 🟢 Verified |
| **EXP-16** | Forensics | [Repository Disaster Simulation & Full Recovery](experiments/04-disaster-recovery/EXP-16-repository-disaster-recovery/README.md) | Advanced | `reflog show main`, `reset --hard 'main@{n}'`, `fsck --full` | 🟢 Verified |
| **EXP-17** | CI/CD | [CI Failure Investigation & Recovery](experiments/08-ci-cd-and-automation/EXP-17-ci-failure-investigation/README.md) | Intermediate | `python ci_runner.py`, log diagnostics, conventional fix | 🟢 Verified |
| **EXP-18** | Security | [Secret-Leak Incident Response](experiments/09-security-and-compliance/EXP-18-secret-leak-incident-response/README.md) | Advanced | `log -S`, `filter-branch`, `reflog expire`, `gc --prune=now` | 🟢 Verified |
| **EXP-19** | Releases | [Broken Release Recovery (Tag Mispointing & Hotfix)](experiments/05-tagging-and-releases/EXP-19-broken-release-recovery/README.md) | Intermediate | `checkout -b release/2.1.x <tag>`, `tag -a v2.1.1`, `merge --no-ff` | 🟢 Verified |
| **EXP-20** | Remotes | [Multi-Developer Integration Scenario](experiments/06-remotes-and-collaboration/EXP-20-multi-developer-integration/README.md) | Advanced | `fetch`, `rebase origin/main`, 3-way conflict merge, `push` | 🟢 Verified |

---

## 🗺️ Progressive Learning Roadmap & Outcomes

```text
Milestone 1: Core Fundamentals & Object Plumbing (EXP-01 to EXP-05)
 └── Master DAG mechanics, Three Trees, manual object construction, and reflog basics.

Milestone 2: Advanced History, Isolation & Branching (EXP-06 to EXP-10)
 └── Master merge topologies (--no-ff, squash), reset vs revert, cherry-picking, stash, and worktrees.

Milestone 3: Forensics, Tagging & Automated Debugging (EXP-11 to EXP-15)
 └── Master detached HEAD rescue, semantic release tags, remote tracking, fsck object recovery, and bisect.

Milestone 4: Real-World Engineering Incidents (EXP-16 to EXP-20)
 └── Master disaster recovery, CI failure remediation, secret leak eradication, hotfix management, and team integration.
```

### What You Will Know After Each Stage
1. **Fundamentals (EXP 01–05):** You understand that Git is a content-addressed object store, not a magic delta recorder. You can manually construct commits from blobs and trees and recover from basic mistakes using `reflog`.
2. **Advanced Git (EXP 06–10):** You can structure clean commit histories, choose optimal merge strategies for enterprise workflows, and use Git worktrees for multitasking without stashing overhead.
3. **Forensics & Debugging (EXP 11–15):** You can track down regressions automatically using binary search (`git bisect run`), analyze dangling database objects with `fsck`, and audit remote tracking divergence.
4. **Engineering Incidents (EXP 16–20):** You can lead incident response for broken releases, resolve complex multi-developer merge conflicts, diagnose failing CI pipelines, and permanently purge leaked credentials from repository history.

---

## 🚀 Quick Start & Sandbox Execution

All experiments are completely self-contained and run in isolated sandboxes to protect your local environment.

### Prerequisites
- Git `>= 2.40`
- Python `>= 3.10`
- PowerShell (Windows / Linux / macOS)

### Running an Experiment
```powershell
# Navigate to any experiment directory
cd experiments/07-debugging-and-bisect/EXP-15-git-bisect-and-bug-localization

# Execute the automated sandbox setup
./setup.ps1

# Enter the isolated sandbox to experiment and practice recovery
cd sandbox
```

### Running the Full Laboratory Test Harness
To validate markdown link integrity, verify 16-section documentation compliance, and test all 20 experiment sandboxes:

```powershell
# Comprehensive Python validation suite
python scripts/verify_experiment.py --all

# Or run the unified pre-commit check script
./scripts/run_all_checks.ps1
```

---

## 🏛️ Architecture & Essential Guides

- **[Git Internals & Object Storage Architecture](docs/architecture/git-internals.md):** Detailed breakdown of object headers, SHA calculation, packfiles, trees, and commit DAG traversal.
- **[Forensic Troubleshooting Playbook](docs/guides/troubleshooting.md):** Emergency runbook for resolving detached HEAD, broken merges, lost commits, and dangling objects.
- **[Interview Preparation Playbook](docs/guides/interview-playbook.md):** Practical version control engineering interview questions and scenario walkthroughs based directly on verified lab experiments.

---

## 🛡️ Security, CI/CD & Governance

- **Continuous Integration:** Automated GitHub Actions (`.github/workflows/ci.yml`) validates markdown formatting, verifies YAML schemas, and runs the experiment validation harness.
- **Secret Detection:** Gitleaks scans all commits and PRs (`.github/workflows/security-scan.yml`).
- **Strict Educational Placeholders:** All demonstrations use explicitly fake values (`EXAMPLE_NOT_A_REAL_SECRET`, `FAKE_KEY_FOR_DOCUMENTATION`).
- **Governance:** PR templates, Issue forms, CODEOWNERS, Dependabot automation, and Conventional Commits enforcement via [CONTRIBUTING.md](CONTRIBUTING.md).
- **License:** [MIT License](LICENSE).
