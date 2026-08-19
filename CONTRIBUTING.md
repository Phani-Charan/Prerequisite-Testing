# Contributing to Git & GitHub Engineering Laboratory

Thank you for contributing to the Git & GitHub Engineering Laboratory. This project is dedicated to practical, reproducible experiments that demonstrate real version control engineering and GitHub automation.

---

## Core Engineering Philosophy

Every contribution and experiment must follow the **Learn → Break → Observe → Recover → Document** cycle:

1. **Learn:** Explain the underlying Git data structures, references, or GitHub mechanisms.
2. **Break:** Intentionally reproduce an edge case, conflict, detachment, or loss condition in an isolated sandbox.
3. **Observe:** Inspect Git’s state using both plumbing and porcelain commands (`cat-file`, `status`, `diff`, `reflog`, `fsck`).
4. **Recover:** Execute the proper Git commands to restore a clean, stable repository state.
5. **Document:** Record exact commands, actual verified terminal outputs, lessons learned, and failure prevention.

---

## Experiment Status System

When contributing or updating an experiment, use the status indicators:

- 🟢 **Verified**: The experiment setup script was executed, verified, and actual logs were recorded.
- 🟡 **In Progress**: Documentation or setup scripts are currently being authored or tested.
- ⚪ **Planned**: Documented in the roadmap for upcoming milestones.
- 🔴 **Needs Investigation**: Identified an anomaly or test failure requiring investigation.

> **CRITICAL RULE:** Never mark an experiment 🟢 **Verified** without executing and testing it locally in an isolated sandbox.

---

## Branching and Commit Standards

### Branch Naming
- `feat/exp-<id>-<short-description>`: Adding new experiment modules.
- `fix/<short-description>`: Correcting documentation or script bugs.
- `docs/<short-description>`: Improving guides, diagrams, or architectural docs.
- `ci/<short-description>`: Updating GitHub Actions or local validation scripts.

### Commit Messages
We adhere to the [Conventional Commits](https://www.conventionalcommits.org/) specification:

- `feat:` A new feature or experiment module
- `fix:` A bug fix in documentation or script
- `docs:` Documentation-only changes
- `chore:` Tooling, configuration, or administrative changes
- `ci:` CI/CD pipeline modifications
- `test:` Adding or updating verification tests

Example:
```bash
git commit -m "feat(exp-01): implement git plumbing and object database experiment"
```

---

## Local Verification Checklist

Before submitting a Pull Request:
1. Run local checks:
   ```powershell
   ./scripts/run_all_checks.ps1
   ```
2. Verify all relative Markdown links are valid.
3. Ensure no credentials, tokens, or environment files are tracked.
4. Ensure your setup script (`setup.ps1`) runs without error and performs complete cleanup.
