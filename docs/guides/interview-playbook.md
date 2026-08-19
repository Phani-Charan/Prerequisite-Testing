# Git & Version Control Engineering Interview Guide

A comprehensive, production-grounded interview preparation playbook based on real scenarios, Git internals, and disaster recovery mechanics verified across the **Git & GitHub Engineering Laboratory** ([EXP-01](../../experiments/01-git-fundamentals/EXP-01-git-plumbing-and-objects/README.md) through [EXP-20](../../experiments/06-remotes-and-collaboration/EXP-20-multi-developer-integration/README.md)).

---

## 🏛️ Section 1: Git Internals & Object Database Architecture

### Q1: What data structure does Git use under the hood, and how is content addressed?
**Answer:**
Git is a content-addressable storage system structured as a **Directed Acyclic Graph (DAG)** of immutable objects stored in `.git/objects/`.
Every object is keyed by the 40-character SHA-1 (or SHA-256) hash of its header (`<type> <size>\0`) concatenated with its byte payload:
- **Blob (`blob`):** Stores raw file content without filename, timestamp, or permissions ([EXP-01](../../experiments/01-git-fundamentals/EXP-01-git-plumbing-and-objects/README.md)).
- **Tree (`tree`):** Represents directories, mapping filenames, UNIX permissions (mode `100644`, `100755`), and blob/subtree hashes.
- **Commit (`commit`):** A top-level metadata node pointing to a root `tree` SHA, zero or more parent commit SHAs, author, committer, timestamp, and commit message.
- **Annotated Tag (`tag`):** An explicit object pointing to a commit SHA with tagger metadata, GPG signature, and release notes ([EXP-12](../../experiments/05-tagging-and-releases/EXP-12-git-tags-and-releases/README.md)).

### Q2: What is the "Three Trees" architecture in Git?
**Answer:**
Git manages state across three distinct layers ([EXP-02](../../experiments/01-git-fundamentals/EXP-02-staging-and-three-trees/README.md)):
1. **Working Directory:** The physical sandbox on your filesystem where you edit files.
2. **Index (Staging Area / Cache):** A binary file at `.git/index` that prepares the exact tree for the next commit snapshot.
3. **HEAD (Repository):** The pointer to the current commit snapshot in history.
- `git diff`: Compares Working Directory vs. Index.
- `git diff --cached` / `git diff --staged`: Compares Index vs. HEAD.
- `git diff HEAD`: Compares Working Directory vs. HEAD.

---

## 🔀 Section 2: Branching, Merging & History Manipulation

### Q3: What is the difference between Fast-Forward, `--no-ff`, and Squash Merges?
**Answer:**
([EXP-06](../../experiments/02-branching-and-merging/EXP-06-merge-strategies/README.md))
- **Fast-Forward (`git merge` when linear):** Simply moves the target branch pointer forward to the tip of the feature branch. No new commit is created; commit history is flat.
- **Non-Fast-Forward (`git merge --no-ff`):** Explicitly creates a 2-parent merge commit node in the DAG even if linear fast-forward was possible, preserving branch topology and pull request boundaries.
- **Squash Merge (`git merge --squash`):** Stages the cumulative diff of all feature branch commits into the Index as a single uncommitted change. When committed, it produces a standard 1-parent commit unlinked from the feature branch's parent history.

### Q4: When should you use `git reset` vs. `git revert`?
**Answer:**
([EXP-07](../../experiments/03-history-manipulation/EXP-07-reset-vs-revert/README.md))
- **`git reset` (Private History):** Moves the current branch pointer backward.
  - `--soft`: Moves `HEAD` only; leaves changes staged in the Index.
  - `--mixed` (default): Moves `HEAD` and resets Index; leaves changes in the Working Directory.
  - `--hard`: Destructively resets `HEAD`, Index, and Working Directory to the target commit.
  - *Rule:* Never use `git reset` on commits already pushed to shared team branches.
- **`git revert` (Public Shared History):** Creates a brand new commit that applies the exact inverse diff of target commits, leaving existing history immutable.
  - For 2-parent merge commits, pass `-m 1` (`git revert -m 1 <merge-sha>`) to designate the mainline parent.

### Q5: What is `git cherry-pick` and how does `-x` help in auditing?
**Answer:**
([EXP-08](../../experiments/03-history-manipulation/EXP-08-cherry-pick/README.md))
`git cherry-pick <sha>` applies the changes introduced by an individual historical commit onto your current `HEAD` as a new commit with a new SHA. Passing `-x` automatically appends `(cherry picked from commit <sha>)` to the commit message, maintaining audit traceability across release and maintenance branches.

---

## 🔍 Section 3: Incident Forensics, Disaster Recovery & Debugging

### Q6: What causes a "Detached HEAD" state and how do you recover unreferenced commits?
**Answer:**
([EXP-11](../../experiments/01-git-fundamentals/EXP-11-detached-head-and-recovery/README.md))
- **Cause:** Checking out a specific commit hash, tag, or remote branch (`git checkout <sha>`) instead of a local branch ref. `.git/HEAD` contains a direct 40-character commit SHA instead of `ref: refs/heads/<branch>`.
- **The Risk:** Commits made in detached HEAD advance `HEAD` but are not attached to any named branch ref. Switching away leaves them dangling.
- **Recovery:**
  1. Run `git reflog` to identify the tip commit SHA of the detached work (`HEAD@{1}`).
  2. Create a named branch pointing to the commit: `git branch <new-branch> 'HEAD@{1}'`.

### Q7: How does `git reflog` work and what are its limits?
**Answer:**
([EXP-05](../../experiments/04-disaster-recovery/EXP-05-reflog-and-commit-recovery/README.md), [EXP-16](../../experiments/04-disaster-recovery/EXP-16-repository-disaster-recovery/README.md))
- `git reflog` (Reference Log) is a local ledger recording every time `HEAD` or a branch pointer moves (commits, resets, checkouts, rebases, merges).
- It allows recovering from accidental `git reset --hard`, branch deletions (`git branch -D`), or botched rebases.
- *Limits:* Reflogs are purely local (never pushed to remotes) and expire by default after 30 days (for unreachable commits) or 90 days (for reachable commits) before `git gc` purges them.

### Q8: What is `git fsck --lost-found` and when is it needed?
**Answer:**
([EXP-14](../../experiments/04-disaster-recovery/EXP-14-git-fsck-and-object-forensics/README.md))
`git fsck --lost-found` scans the object database directly for all dangling (unreachable) commits, trees, and blobs that have no branch, tag, or reflog pointers referencing them (e.g. dropped stashes via `git stash drop`). It writes recovered commit objects to `.git/lost-found/commit/` and trees/blobs to `.git/lost-found/other/` for direct inspection and restoration.

### Q9: How does `git bisect` localize regressions in $O(\log N)$ time?
**Answer:**
([EXP-15](../../experiments/07-debugging-and-bisect/EXP-15-git-bisect-and-bug-localization/README.md))
`git bisect` performs a binary search over the commit graph between a known good commit (`git bisect good <sha>`) and a known bad commit (`git bisect bad <sha>`). At each step, Git checks out the midpoint commit. With `git bisect run <test_script>`, the entire process is automated: exit code 0 marks the commit good, non-zero (1–127 except 125) marks bad, and exit code 125 skips untestable commits, isolating the root-cause commit in $\approx \log_2(N)$ steps.

---

## 🛡️ Section 4: Production Governance, CI/CD & Security

### Q10: Why is running `git rm secret.env && git commit` insufficient after leaking an API key?
**Answer:**
([EXP-18](../../experiments/09-security-and-compliance/EXP-18-secret-leak-incident-response/README.md))
Git is an immutable append-only ledger. A deletion commit creates a new tree snapshot without the file, but the secret remains permanently encoded in previous commit objects and reachable via `git log -p` or commit checkouts.
- **Remediation Protocol:**
  1. *Immediate Revocation:* Treat the key as compromised and rotate it on the provider side.
  2. *History Sanitization:* Use history rewriting tools (`git filter-branch` / `git-filter-repo`) to purge the secret from all historical commit trees.
  3. *Reflog Expiration & GC:* Expire reflog references (`git reflog expire --expire=now --all`) and run `git gc --prune=now --aggressive` to delete dangling unreferenced blobs from disk.

### Q11: How do Git Worktrees differ from multiple repository clones?
**Answer:**
([EXP-10](../../experiments/04-work-in-progress-and-isolation/EXP-10-git-worktrees/README.md))
`git worktree add <path> <branch>` attaches multiple independent filesystem directories to a **single shared `.git` object database**.
- Unlike creating multiple full clones, worktrees share object storage, branches, and remotes, saving disk space and network bandwidth.
- Allows simultaneous checkouts of different branches (e.g. running an urgent hotfix without stashing or interrupting long-running local tests).
- Git prevents checking out the same branch in more than one worktree at a time to avoid index corruption.

---

## 🎯 Summary Matrix: Common Scenarios & Emergency Commands

| Real-World Scenario | Diagnostic Command | Immediate Resolution Command | Experiment Reference |
| :--- | :--- | :--- | :---: |
| Accidental `git reset --hard HEAD~3` | `git reflog show main` | `git reset --hard 'main@{1}'` | [EXP-05](../../experiments/04-disaster-recovery/EXP-05-reflog-and-commit-recovery/README.md), [EXP-16](../../experiments/04-disaster-recovery/EXP-16-repository-disaster-recovery/README.md) |
| Commits made in detached HEAD | `git status`, `git reflog` | `git branch feat/rescued 'HEAD@{1}'` | [EXP-11](../../experiments/01-git-fundamentals/EXP-11-detached-head-and-recovery/README.md) |
| Accidental `git stash drop` | `git fsck --lost-found` | `git checkout <dangling-sha> -- <file>` | [EXP-14](../../experiments/04-disaster-recovery/EXP-14-git-fsck-and-object-forensics/README.md) |
| Upstream branch divergence | `git log main..origin/main` | `git pull --rebase origin main` | [EXP-13](../../experiments/06-remotes-and-collaboration/EXP-13-remote-tracking-and-divergence/README.md), [EXP-20](../../experiments/06-remotes-and-collaboration/EXP-20-multi-developer-integration/README.md) |
| Automated regression debugging | `python test.py` | `git bisect run python test.py` | [EXP-15](../../experiments/07-debugging-and-bisect/EXP-15-git-bisect-and-bug-localization/README.md) |
| Production release hotfix | `git show <bad-tag>` | `git checkout -b release/1.x <bad-tag>` $\rightarrow$ tag `v1.0.1` | [EXP-19](../../experiments/05-tagging-and-releases/EXP-19-broken-release-recovery/README.md) |
