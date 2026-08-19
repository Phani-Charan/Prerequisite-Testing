# EXP-14: Git fsck & Object Forensics (Dangling Objects & Dropped Stash Rescue)

**Status:** 🟢 Verified  
**Category:** Disaster Recovery & Forensics  
**Complexity:** Advanced  

---

## Objective
Perform low-level Git object forensics using `git fsck --lost-found` to uncover, analyze, and restore dangling commits, dropped stashes, and orphaned file trees that are no longer reachable via branch references or the reference log.

---

## Theoretical Background
In Git, data is stored in immutable content-addressed objects in `.git/objects/`. A reference (`refs/heads/*`, `refs/tags/*`, `refs/stash`) is merely a pointer to an object:
- When a branch is force-deleted (`git branch -D`) or a stash is dropped (`git stash drop`), only the pointer file is deleted.
- The underlying commit, tree, and blob objects remain physically present in `.git/objects/` as **dangling (unreachable) objects**.
- **`git fsck --lost-found`**: Scans the entire object database, verifies graph reachability, identifies all dangling objects, and exports them into `.git/lost-found/commit/` and `.git/lost-found/other/` (trees/blobs).
- These orphaned objects remain recoverable until Git executes garbage collection (`git gc`) after their grace period expires.

---

## The "Break" Scenario
An engineer drafted a critical architectural document (`architecture.md`), stashed it, and accidentally dropped the stash (`git stash drop`). Concurrently, a temporary hotfix branch was force-deleted and its reflog expired. Both the architecture file and the hotfix branch appear completely lost.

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
1. Initialize the sandbox repository and observe that `architecture.md` and `temp-hotfix` are missing from status and branch lists.
2. Run `git fsck --lost-found` to scan the object database.
3. Observe the identified dangling commit hashes emitted by `fsck`.
4. Inspect the recovered files written into `.git/lost-found/commit/` using `git log -n 1 --oneline <hash>`.
5. Identify the dropped stash commit containing `architecture.md`.
6. Restore `architecture.md` directly from the dangling stash commit tree: `git checkout <stash-hash> -- architecture.md`.
7. Identify the dangling zero-day hotfix commit.
8. Recreate the lost branch pointing to the dangling commit: `git branch rescue/emergency-hotfix <commit-hash>`.
9. Verify that both the architecture document and the hotfix branch are 100% restored.

---

## Commands Executed
```bash
# 1. Run filesystem check and export lost objects
git fsck --lost-found

# 2. Inspect dangling commits
git log -n 1 --oneline .git/lost-found/commit/*

# 3. Restore lost file from dangling stash commit
git checkout <dangling-stash-sha> -- architecture.md
cat architecture.md

# 4. Restore lost branch from dangling commit
git branch rescue/emergency-hotfix <dangling-commit-sha>
git log --oneline rescue/emergency-hotfix -n 2
```

---

## Expected Result
- `git fsck --lost-found` uncovers unreferenced commits from dropped stashes and deleted branches.
- Files can be checked out directly from dangling tree objects.
- Creating a named branch restores full commit history and parent linkages.

---

## Actual Observed Output
```text
=== 1. CHECK REPOSITORY STATE (All dropped files/branches missing) ===
On branch main
nothing to commit, working tree clean
* main
False
False

=== 2. RUNNING GIT FSCK --LOST-FOUND ===
dangling commit 24f630eb65197032227cdb797aea3eba87c96d6a
dangling commit cec38a93102e9cf15a3a00f06e6e859bb1fb6f6b

=== 3. INSPECTING RECOVERED DANGLING COMMITS IN .git/lost-found/commit ===
Dangling Commit: 24f630eb65197032227cdb797aea3eba87c96d6a
24f630e On main: temp architecture plan
Dangling Commit: cec38a93102e9cf15a3a00f06e6e859bb1fb6f6b
cec38a9 fix(security): emergency standalone zero-day patch

=== 4. RESTORING LOST ARCHITECTURE FILE FROM DROPPED STASH COMMIT ===
Restoring from stash commit: 24f630eb65197032227cdb797aea3eba87c96d6a
# Enterprise Architecture Plan
- Microservices architecture
- Event-driven Kafka bus
- PostgreSQL sharding

=== 5. RESTORING DELETED HOTFIX BRANCH FROM DANGLING COMMIT ===
Restoring from commit: cec38a93102e9cf15a3a00f06e6e859bb1fb6f6b
cec38a9 fix(security): emergency standalone zero-day patch
36196ce feat: initial system baseline
```

---

## Recovery & Resolution
- **For Stashes:** Stashes in Git are commits with 2 or 3 parents (representing the working tree, index, and untracked files). Even after `git stash drop`, extracting files from the dangling commit (`git checkout <sha> -- <file>`) restores the exact snapshot.
- **For Deleted Branches:** Attach a new branch pointer to the dangling commit SHA: `git branch <new-branch> <sha>`.

---

## What I Learned
- Git is append-only by design; deleting a branch or dropping a stash does not delete the underlying file data immediately.
- `git fsck` is the ultimate forensic tool for repository data recovery when `git reflog` has expired or is unavailable.
- Regular `git gc` operations clean up unreachable objects older than 30-90 days, so forensic recovery should be performed promptly after data loss.

---

## Common Mistakes & Antipatterns
- **Assuming dropped stashes are permanently lost:** Running `git fsck --lost-found` will locate dropped stash commits as long as garbage collection has not run.
- **Running `git prune` or `git gc --prune=now` during an incident:** Premature garbage collection permanently purges dangling objects.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
