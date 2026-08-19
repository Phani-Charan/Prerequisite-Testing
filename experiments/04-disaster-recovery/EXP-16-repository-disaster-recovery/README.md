# EXP-16: Repository Disaster Simulation & Full Recovery

**Status:** 🟢 Verified  
**Category:** Disaster Recovery & Forensics  
**Complexity:** Advanced  

---

## Objective
Simulate a catastrophic multi-stage engineering incident—consisting of an accidental destructive hard reset on `main` that purges migration and feature commits, combined with the accidental force-deletion of a production release branch—and execute a complete forensic recovery using `git reflog`, commit selectors, and `git fsck`.

---

## Theoretical Background
In Git, commits are immutable directed acyclic graph (DAG) nodes stored in `.git/objects/`. Destructive commands like `git reset --hard` or `git branch -D` only manipulate reference pointers:
- The commits themselves remain physically in the object database.
- Git maintains reference logs in `.git/logs/refs/heads/<branch>` and `.git/logs/HEAD`.
- Every branch pointer update (commit, checkout, reset, rebase, merge) records the previous SHA, the new SHA, the author, and a human-readable action description.
- Reflog entries can be addressed using positional selectors (e.g. `'main@{1}'`, `'HEAD@{5}'`) or raw commit hashes.

---

## Real-World Scenario
During a late-night production database deployment, an engineer meant to discard a single uncommitted local test file. Instead, they ran `git reset --hard HEAD~4` on `main`, obliterating 4 critical commits including SQL schema migrations and authentication middleware. In a state of confusion, the engineer also accidentally deleted the active `release/2.0` branch.

---

## The "Break" Scenario
The repository's `main` branch is rewound to an initial baseline commit. SQL migration scripts and authentication files disappear from disk. The `release/2.0` branch is deleted from the branch list.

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
1. Initialize the sandbox repository and observe the disaster state: `git status`, `git branch -a`, and `git log --oneline`.
2. Inspect the branch reflog for `main`: `git reflog show main -n 6`.
3. Identify the pre-reset commit tip (`main@{1}`) containing the compliance audit migration.
4. Restore `main` to its pre-disaster state: `git reset --hard 'main@{1}'`.
5. Verify that all 5 commits and migration files are restored to the working directory.
6. Inspect the global `HEAD` reflog to locate the tip of the deleted release branch: `git reflog show HEAD -n 10`.
7. Identify the commit `feat(release): enable enterprise flags for v2.0` (`HEAD@{5}`).
8. Recreate the deleted branch: `git branch release/2.0 'HEAD@{5}'`.
9. Run `git fsck --full` to verify complete repository health and database integrity.

---

## Commands Executed
```bash
# 1. Observe disaster state
git status
git branch -a
git log --oneline

# 2. Inspect reflog for damaged main branch
git reflog show main -n 6

# 3. Restore main branch to pre-reset tip
git reset --hard 'main@{1}'
git log --oneline -n 5

# 4. Locate and restore deleted release branch
git reflog show HEAD -n 10
git branch release/2.0 'HEAD@{5}'
git log --oneline release/2.0 -n 2

# 5. Verify database integrity and restored files
git fsck --full
ls
```

---

## Expected Result
- The `main` branch pointer is restored to its pre-reset tip with all 4 lost commits recovered.
- All deleted SQL files and auth middleware are restored to the working tree.
- The `release/2.0` branch is recreated at its exact pre-deletion commit.
- `git fsck` confirms zero database corruption.

---

## Actual Observed Output
```text
=== 1. OBSERVE DISASTER STATE ===
On branch main
nothing to commit, working tree clean
* main
e6f985a feat: initial enterprise baseline

=== 2. INSPECT REFLOG FOR DAMAGED MAIN BRANCH ===
e6f985a main@{0}: reset: moving to HEAD~4
db5a65f main@{1}: commit: feat(migration): add compliance audit log schema
beceb66 main@{2}: commit: feat(auth): implement JWT token verification middleware
736f171 main@{3}: commit: feat(migration): add user schema migration
98a20b4 main@{4}: commit: feat(db): configure database cluster connection
e6f985a main@{5}: commit (initial): feat: initial enterprise baseline

=== 3. RECOVER MAIN BRANCH TO PRE-DISASTER TIP VIA REFLOG ===
HEAD is now at db5a65f feat(migration): add compliance audit log schema
db5a65f feat(migration): add compliance audit log schema
beceb66 feat(auth): implement JWT token verification middleware
736f171 feat(migration): add user schema migration
98a20b4 feat(db): configure database cluster connection
e6f985a feat: initial enterprise baseline

=== 4. INSPECT REFLOG FOR DELETED RELEASE BRANCH & RESTORE ===
db5a65f HEAD@{0}: reset: moving to main@{1}
e6f985a HEAD@{1}: reset: moving to HEAD~4
db5a65f HEAD@{2}: commit: feat(migration): add compliance audit log schema
beceb66 HEAD@{3}: commit: feat(auth): implement JWT token verification middleware
736f171 HEAD@{4}: checkout: moving from release/2.0 to main
931d0cd HEAD@{5}: commit: feat(release): enable enterprise flags for v2.0
736f171 HEAD@{6}: checkout: moving from main to release/2.0
736f171 HEAD@{7}: commit: feat(migration): add user schema migration

931d0cd feat(release): enable enterprise flags for v2.0
736f171 feat(migration): add user schema migration

=== 5. VERIFY RECOVERED REPOSITORY INTEGRITY ===
app.js
auth.js
db.js
migration_001.sql
migration_002.sql
```

---

## Diagnosis
The disaster was caused by executing `git reset --hard` instead of targeted uncommitted file removal, moving the branch pointer back 4 generations without safety prompts, followed by an unintended branch deletion. Because Git's reflog records every pointer change, the exact historical SHAs were preserved and easily addressable.

---

## Recovery & Resolution
- **Restoring reset branch:** Ran `git reset --hard 'main@{1}'` to advance the branch pointer back to the pre-reset commit.
- **Restoring deleted branch:** Identified the commit SHA before the checkout event (`HEAD@{5}`) and recreated the branch with `git branch release/2.0 <sha>`.

---

## Verification
- Verified working tree contains all restored files: `app.js`, `auth.js`, `db.js`, `migration_001.sql`, `migration_002.sql`.
- Verified `git log` reflects full linear history.
- Verified `release/2.0` branch is restored and functional.
- Verified `git fsck --full` reports no dangling corruption.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```

---

## What I Learned
- Git almost never destroys committed data immediately; even destructive resets only move pointer references.
- `git reflog show <branch>` isolates reflog events for a single branch, making recovery significantly easier than sifting through global `HEAD` events.
- In incident response situations, remaining calm and checking `git reflog` before running any further destructive commands prevents permanent data loss.

---

## Common Mistakes & Antipatterns
- **Attempting to fix a hard reset with another hard reset without checking reflog:** Stacking blind resets creates confusion in the reflog.
- **Running `git gc --prune=now` during an active incident:** Flushes dangling objects and clears the reflog prematurely.
