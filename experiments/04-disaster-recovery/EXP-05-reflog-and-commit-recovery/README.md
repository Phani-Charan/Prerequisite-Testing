# EXP-05: Git Reflog & Lost Commit Recovery

**Status:** 🟢 Verified  
**Category:** Disaster Recovery & Forensics  
**Complexity:** Advanced  

---

## Objective
Simulate a catastrophic data loss event where recent commits are wiped from the active branch via a destructive `git reset --hard`, investigate Git’s reference log (`git reflog`) to locate orphaned commit hashes, and perform forensic recovery to restore 100% of the lost commits and file state.

---

## Theoretical Background
In Git, commits are immutable objects stored in `.git/objects/`. When you execute a destructive pointer reset (`git reset --hard HEAD~3`) or delete a branch (`git branch -D`), Git does not immediately delete the commit objects from disk. Instead:
- Git updates the branch ref pointer in `.git/refs/heads/`.
- The unreferenced commits become "orphaned" or "dangling".
- Git writes an append-only audit trail in the **Reference Log** (`.git/logs/HEAD`).
- Orphaned commits remain fully recoverable until garbage collection (`git gc`) runs after their grace period expires (default: 30 to 90 days).

---

## The "Break" Scenario
A repository has four commits implementing a database module with pooling, retries, and health checks. An engineer accidentally runs `git reset --hard HEAD~3`, destroying the last three commits from the branch history and resetting disk files back to the baseline.

---

## Prerequisites
- Git `>= 2.40`
- PowerShell on Windows or Bash on Linux/macOS

---

## Setup
```powershell
./setup.ps1
cd sandbox
```

---

## Step-by-Step Procedure
1. Initialize the sandbox repository and observe the four commits using `git log --oneline -n 4`.
2. Induce the disaster by running `git reset --hard HEAD~3`.
3. Verify that `git log --oneline` shows only the initial baseline commit, and that `database.py` lost all feature functions.
4. Query the local reference log using `git reflog -n 5`.
5. Identify the commit hash and reflog index immediately prior to the reset (`HEAD@{1}`).
6. Execute forensic recovery: `git reset --hard 'HEAD@{1}'` (or create a rescue branch: `git branch rescue-branch 'HEAD@{1}'`).
7. Verify with `git log` and file inspection that all three lost commits and code lines are completely restored.

---

## Commands Executed
```bash
# 1. Inspect initial full commit history
git log --oneline -n 4

# 2. Induce destructive loss
git reset --hard HEAD~3

# 3. Verify commits are missing from log
git log --oneline
cat database.py

# 4. Inspect the reference log audit trail
git reflog -n 5

# 5. Restore branch pointer to the pre-reset commit
# (Note: In PowerShell, quote 'HEAD@{1}' to prevent brace expansion errors)
git reset --hard 'HEAD@{1}'

# 6. Verify full recovery
git log --oneline -n 4
cat database.py
git status
```

---

## Expected Result
- After `git reset --hard HEAD~3`, standard `git log` hides the 3 recent commits.
- `git reflog` preserves the exact timeline of `HEAD` pointer movements.
- Restoring to `HEAD@{1}` recovers the entire commit chain with zero data loss.

---

## Actual Observed Output
```text
=== 1. FULL COMMIT LOG (Before Disaster) ===
2790b14 feat(db): implement automated health check query
b3af95f feat(db): add transaction retry mechanism
0636475 feat(db): add connection pooling
5a8cdfd feat: initial database connection baseline

=== 2. INDUCING DISASTER: DESTRUCTIVE HARD RESET ===
HEAD is now at 5a8cdfd feat: initial database connection baseline

=== 3. COMMIT LOG AFTER HARD RESET (Commits Vanished) ===
5a8cdfd feat: initial database connection baseline
def connect_db():
    return 'Connected to SQLite'

=== 4. INSPECTING REFLOG (Git's Safety Net) ===
5a8cdfd HEAD@{0}: reset: moving to HEAD~3
2790b14 HEAD@{1}: commit: feat(db): implement automated health check query
b3af95f HEAD@{2}: commit: feat(db): add transaction retry mechanism
0636475 HEAD@{3}: commit: feat(db): add connection pooling
5a8cdfd HEAD@{4}: commit (initial): feat: initial database connection baseline

=== 5. EXECUTING FORENSIC RECOVERY VIA REFLOG ===
HEAD is now at 2790b14 feat(db): implement automated health check query

=== 6. VERIFYING RESTORED COMMIT LOG & FILE STATE ===
2790b14 feat(db): implement automated health check query
b3af95f feat(db): add transaction retry mechanism
0636475 feat(db): add connection pooling
5a8cdfd feat: initial database connection baseline
def connect_db():
    return 'Connected to SQLite'

def pool_connections():
    return {'pool_size': 10}

def retry_transaction(fn):
    pass

def health_check():
    return 'DB_HEALTHY'
On branch main
nothing to commit, working tree clean
```

---

## Recovery & Resolution
- If commits are lost via pointer movement, use `git reflog` to locate the target SHA.
- Use `git reset --hard 'HEAD@{n}'` to move the current branch back, or use `git branch <branch-name> <commit-sha>` to create a new branch at that commit without touching the current working tree.

---

## What I Learned
- `git reset --hard` moves references and overwrites the working tree, but does not delete committed objects from `.git/objects/`.
- The `reflog` is local to each machine and is not pushed to remote repositories.
- In PowerShell, syntax containing curly braces such as `HEAD@{1}` must be wrapped in quotes (`'HEAD@{1}'` or `"HEAD@{1}"`) to avoid PowerShell parser errors.

---

## Common Mistakes & Antipatterns
- **Panicking and cloning a fresh copy:** Discarding a local repo when commits are missing destroys the local `reflog` which contains the only record of unpushed commits.
- **Running `git gc --prune=now`:** Forcing aggressive garbage collection purges orphaned objects immediately, destroying the ability to recover via reflog.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
