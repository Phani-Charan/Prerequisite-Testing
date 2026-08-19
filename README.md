# Git & GitHub Engineering Laboratory

A hands-on, reproducible engineering laboratory for **developing and demonstrating practical skills** in version control architecture, Git internals, branching and merging workflows, GitHub collaboration governance, continuous integration (CI/CD), security compliance, and forensic disaster recovery.

---

## 🎯 Engineering Philosophy

Every experiment in this laboratory follows an active, practical learning loop:

$$\text{Learn} \longrightarrow \text{Break} \longrightarrow \text{Observe} \longrightarrow \text{Recover} \longrightarrow \text{Document}$$

1. **Learn:** Examine the underlying Git data structures, references, and Directed Acyclic Graph (DAG) mechanics.
2. **Break:** Intentionally induce a conflict, detached HEAD, history divergence, CI failure, secret leak, or repository disaster in an isolated sandbox.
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

### Milestone 1: Core Fundamentals & Incident Recovery (🟢 Verified)

| ID | Experiment Title | Category | Complexity | Key Commands | Status |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **EXP-01** | [Git Plumbing & Object Database Internals](experiments/01-git-fundamentals/EXP-01-git-plumbing-and-objects/README.md) | Fundamentals | Intermediate | `hash-object`, `cat-file`, `write-tree`, `commit-tree` | 🟢 Verified |
| **EXP-02** | [Staging Area & The Three Trees Model](experiments/01-git-fundamentals/EXP-02-staging-and-three-trees/README.md) | Fundamentals | Beginner | `diff`, `diff --cached`, `add -p`, `restore --staged` | 🟢 Verified |
| **EXP-03** | [3-Way Merge Conflicts & Resolution](experiments/02-branching-and-merging/EXP-03-merge-conflicts-and-resolution/README.md) | Branching | Intermediate | `merge`, `merge-base`, `checkout --ours/--theirs`, `merge --abort` | 🟢 Verified |
| **EXP-04** | [Interactive Rebase & Commit Hygiene](experiments/03-history-manipulation/EXP-04-interactive-rebase-and-hygiene/README.md) | History | Intermediate | `rebase -i`, `squash`, `fixup`, `reword`, `drop` | 🟢 Verified |
| **EXP-05** | [Git Reflog & Lost Commit Recovery](experiments/04-disaster-recovery/EXP-05-reflog-and-commit-recovery/README.md) | Forensics | Advanced | `reflog`, `reset --hard`, `branch <name> HEAD@{n}` | 🟢 Verified |

---

### Milestone 2: Advanced History, Isolation & Branching (🟢 Verified)

| ID | Experiment Title | Category | Complexity | Key Commands | Status |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **EXP-06** | [Merge Strategies (Fast-Forward, --no-ff, Squash)](experiments/02-branching-and-merging/EXP-06-merge-strategies/README.md) | Branching | Intermediate | `merge`, `merge --no-ff`, `merge --squash` | 🟢 Verified |
| **EXP-07** | [Reset vs Revert (Soft, Mixed, Hard & Merge Reverts)](experiments/03-history-manipulation/EXP-07-reset-vs-revert/README.md) | History | Intermediate | `reset --soft/--mixed/--hard`, `revert`, `revert -m 1` | 🟢 Verified |
| **EXP-08** | [Cherry-Pick (Selective Porting & Ranges)](experiments/03-history-manipulation/EXP-08-cherry-pick/README.md) | History | Intermediate | `cherry-pick -x`, `cherry-pick A..B`, `cherry-pick --abort` | 🟢 Verified |
| **EXP-09** | [Git Stash (Untracked Files & Stash Branches)](experiments/04-work-in-progress-and-isolation/EXP-09-git-stash/README.md) | Isolation | Intermediate | `stash push -u`, `stash show -p`, `stash branch` | 🟢 Verified |
| **EXP-10** | [Git Worktrees (Concurrent Multi-Branch Development)](experiments/04-work-in-progress-and-isolation/EXP-10-git-worktrees/README.md) | Isolation | Advanced | `worktree add`, `worktree list`, `worktree remove/prune` | 🟢 Verified |

---

### Milestone 3: Forensics, Tagging & Automated Debugging (🟢 Verified)

| ID | Experiment Title | Category | Complexity | Key Commands | Status |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **EXP-11** | [Detached HEAD State & Headless Commit Rescue](experiments/01-git-fundamentals/EXP-11-detached-head-and-recovery/README.md) | Fundamentals | Intermediate | `checkout <sha>`, `HEAD`, `branch <name> HEAD@{n}` | 🟢 Verified |
| **EXP-12** | [Git Tags & Release History (Lightweight vs Annotated)](experiments/05-tagging-and-releases/EXP-12-git-tags-and-releases/README.md) | Releases | Intermediate | `tag -a`, `tag`, `cat-file -t`, `describe --tags` | 🟢 Verified |
| **EXP-13** | [Remote Tracking & Branch Divergence](experiments/06-remotes-and-collaboration/EXP-13-remote-tracking-and-divergence/README.md) | Remotes | Intermediate | `remote -v`, `fetch`, `pull --rebase`, `main..origin/main` | 🟢 Verified |
| **EXP-14** | [Git fsck & Object Forensics (Dangling Objects)](experiments/04-disaster-recovery/EXP-14-git-fsck-and-object-forensics/README.md) | Forensics | Advanced | `fsck --lost-found`, `cat-file -p`, `checkout <sha> -- <file>` | 🟢 Verified |
| **EXP-15** | [Git bisect & Automated Bug Localization](experiments/07-debugging-and-bisect/EXP-15-git-bisect-and-bug-localization/README.md) | Debugging | Advanced | `bisect start/bad/good`, `bisect run`, `bisect reset` | 🟢 Verified |

---

### Milestone 4: Real-World Engineering Incidents (🟢 Verified)

| ID | Experiment Title | Category | Complexity | Key Commands | Status |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **EXP-16** | [Repository Disaster Simulation & Full Recovery](experiments/04-disaster-recovery/EXP-16-repository-disaster-recovery/README.md) | Forensics | Advanced | `reflog show main`, `reset --hard 'main@{n}'`, `fsck --full` | 🟢 Verified |
| **EXP-17** | [CI Failure Investigation & Recovery](experiments/08-ci-cd-and-automation/EXP-17-ci-failure-investigation/README.md) | CI/CD | Intermediate | `python ci_runner.py`, log diagnostics, conventional fix | 🟢 Verified |
| **EXP-18** | [Secret-Leak Incident Response](experiments/09-security-and-compliance/EXP-18-secret-leak-incident-response/README.md) | Security | Advanced | `log -S`, `filter-branch`, `reflog expire`, `gc --prune=now` | 🟢 Verified |
| **EXP-19** | [Broken Release Recovery (Tag Mispointing & Hotfix)](experiments/05-tagging-and-releases/EXP-19-broken-release-recovery/README.md) | Releases | Intermediate | `checkout -b release/2.1.x <tag>`, `tag -a v2.1.1`, `merge --no-ff` | 🟢 Verified |
| **EXP-20** | [Multi-Developer Integration Scenario](experiments/06-remotes-and-collaboration/EXP-20-multi-developer-integration/README.md) | Remotes | Advanced | `fetch`, `rebase origin/main`, 3-way conflict merge, `push` | 🟢 Verified |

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
Each experiment contains a standalone `setup.ps1` script. For example, to set up the sandbox for EXP-16:

```powershell
cd experiments/04-disaster-recovery/EXP-16-repository-disaster-recovery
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
