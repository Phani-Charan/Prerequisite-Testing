# Git & GitHub Engineering Laboratory

A hands-on, reproducible engineering laboratory for **developing and demonstrating practical skills** in version control architecture, Git internals, branching and merging workflows, GitHub collaboration governance, continuous integration (CI/CD), and forensic disaster recovery.

---

## 🎯 Engineering Philosophy

Every experiment in this laboratory follows an active, practical learning loop:

$$\text{Learn} \longrightarrow \text{Break} \longrightarrow \text{Observe} \longrightarrow \text{Recover} \longrightarrow \text{Document}$$

1. **Learn:** Examine the underlying Git data structures, references, and Directed Acyclic Graph (DAG) mechanics.
2. **Break:** Intentionally induce a conflict, detached HEAD, history divergence, or accidental data loss in an isolated sandbox.
3. **Observe:** Inspect Git’s internal and external state using plumbing and forensic commands (`cat-file`, `status`, `diff`, `reflog`, `fsck`).
4. **Recover:** Execute the proper Git commands to restore a clean, stable repository state.
5. **Document:** Record the exact commands, actual verified terminal outputs, lessons learned, and failure prevention strategies.

---

## 📊 Experiment Status System & Lifecycle

To ensure strict engineering credibility, every module progresses through an audited lifecycle:

$$\text{PLANNED} \longrightarrow \text{IMPLEMENTED} \longrightarrow \text{TESTING} \longrightarrow \text{VERIFIED}$$

| Status Icon | Status | Definition |
| :--- | :--- | :--- |
| 🟢 | **Verified** | Setup script executed locally, experiment procedure run, outputs observed, recovery tested, cleanup confirmed, and real logs documented. |
| 🟡 | **In Progress** | Setup script or documentation actively being authored and tested. |
| ⚪ | **Planned** | Scoped and structured in the roadmap, scheduled for upcoming milestones. |
| 🔴 | **Needs Investigation** | Anomaly encountered during script execution or test verification requiring debugging. |

> **Strict Verification Rule:** An experiment is marked 🟢 **Verified** *only* after its automated setup script, full procedure, and recovery steps have been physically executed and tested in an isolated sandbox with authentic logs recorded.

---

## 🧪 Laboratory Experiment Matrix

### Milestone 1: Core Fundamentals & Incident Recovery (All 🟢 Verified)

| ID | Experiment Title | Category | Complexity | Lifecycle State | Status |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **EXP-01** | [Git Plumbing & Object Database Internals](experiments/01-git-fundamentals/EXP-01-git-plumbing-and-objects/README.md) | Fundamentals | Intermediate | Executed & Tested | 🟢 Verified |
| **EXP-02** | [Staging Area & The Three Trees Model](experiments/01-git-fundamentals/EXP-02-staging-and-three-trees/README.md) | Fundamentals | Beginner | Executed & Tested | 🟢 Verified |
| **EXP-03** | [3-Way Merge Conflicts & Resolution](experiments/02-branching-and-merging/EXP-03-merge-conflicts-and-resolution/README.md) | Branching | Intermediate | Executed & Tested | 🟢 Verified |
| **EXP-04** | [Interactive Rebase & Commit Hygiene](experiments/03-history-manipulation/EXP-04-interactive-rebase-and-hygiene/README.md) | History | Intermediate | Executed & Tested | 🟢 Verified |
| **EXP-05** | [Git Reflog & Lost Commit Recovery](experiments/04-disaster-recovery/EXP-05-reflog-and-commit-recovery/README.md) | Forensics | Advanced | Executed & Tested | 🟢 Verified |

---

### Upcoming Milestones (Roadmap)

<details>
<summary><b>Milestone 2: Advanced History, Isolation & Branching (⚪ Planned)</b></summary>

| ID | Title | Category | Status |
| :--- | :--- | :--- | :---: |
| **EXP-06** | Fast-Forward vs Three-Way (`--no-ff`) Merges | Branching | ⚪ Planned |
| **EXP-07** | Reset (`--soft`, `--mixed`, `--hard`) vs Revert | History | ⚪ Planned |
| **EXP-08** | Cherry-Pick, Range-Picks & Conflict Porting | History | ⚪ Planned |
| **EXP-09** | Git Stash Workflows (`push`, `pop`, `keep-index`, `-u`) | Isolation | ⚪ Planned |
| **EXP-10** | Git Worktrees for Parallel Multitasking | Isolation | ⚪ Planned |

</details>

<details>
<summary><b>Milestone 3: Forensics, Tagging & Automated Debugging (⚪ Planned)</b></summary>

| ID | Title | Category | Status |
| :--- | :--- | :--- | :---: |
| **EXP-11** | Detached HEAD State & Headless Commit Rescue | Fundamentals | ⚪ Planned |
| **EXP-12** | Semantic Versioning & Lightweight vs Annotated Tags | Releases | ⚪ Planned |
| **EXP-13** | Remote Tracking Branches & Upstream Synchronization | Remotes | ⚪ Planned |
| **EXP-14** | Dangling Blob Recovery & `git fsck --lost-found` | Forensics | ⚪ Planned |
| **EXP-15** | Automated Regression Hunting with `git bisect` | Debugging | ⚪ Planned |

</details>

<details>
<summary><b>Milestone 4: Enterprise GitHub, CI/CD & Governance (⚪ Planned)</b></summary>

| ID | Title | Category | Status |
| :--- | :--- | :--- | :---: |
| **EXP-16** | Pull Request Lifecycle, Drafts & Code Review Protocols | Governance | ⚪ Planned |
| **EXP-17** | Issue Triage, Labels, Milestones & GitHub Projects | Project Mgmt | ⚪ Planned |
| **EXP-18** | Branch Protection Rulesets & Status Gate Enforcement | Security | ⚪ Planned |
| **EXP-19** | CODEOWNERS & Granular Security Boundaries | Security | ⚪ Planned |
| **EXP-20** | Automated Release Pipeline with GitHub Actions | Automation | ⚪ Planned |

</details>

---

## 🏛️ Architectural Documentation & Guides

- **[Git Internals & The Object Model](docs/architecture/git-internals.md):** Deep-dive into content-addressable storage, object hashing, blobs, trees, commits, and DAG traversal.
- **[Forensic Troubleshooting Playbook](docs/guides/troubleshooting.md):** Incident recovery recipes for detached HEAD, broken merges, lost commits, and dangling objects.

---

## 🛠️ Local Verification & Sandbox Execution

All experiments run in isolated sandbox repositories to prevent accidental mutation of the main repository.

### Running Local Validation
To validate markdown syntax, link integrity, and script validity:

```powershell
# Run comprehensive repository checks
./scripts/run_all_checks.ps1
```

### Running an Experiment Sandbox
Each experiment contains a standalone `setup.ps1` script. For example, to set up the sandbox for EXP-03:

```powershell
cd experiments/02-branching-and-merging/EXP-03-merge-conflicts-and-resolution
./setup.ps1
cd sandbox
```

---

## 🛡️ Repository Governance & Automation

- **Automated CI/CD:** Workflows in `.github/workflows/` validate markdown formatting, verify YAML schemas, and check link validity.
- **Secret Detection:** Gitleaks scans repository commits on every push and pull request.
- **Contribution Standards:** PR templates, Issue forms, and Conventional Commits enforcement via [CONTRIBUTING.md](CONTRIBUTING.md).
- **Security Policy:** Documented in [SECURITY.md](SECURITY.md).
- **License:** [MIT License](LICENSE).
