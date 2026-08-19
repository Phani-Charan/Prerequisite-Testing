# EXP-09: Git Stash (Work-in-Progress Isolation, Untracked Files & Stash Branches)

**Status:** 🟢 Verified  
**Category:** Isolation & Work-in-Progress  
**Complexity:** Intermediate  

---

## Objective
Demonstrate how to isolate dirty, uncommitted working tree and index modifications (including untracked files) using `git stash`, inspect stash storage, apply hotfixes to clean branches, and safely extract stashes into dedicated feature branches via `git stash branch`.

---

## Theoretical Background
The Git Stash (`.git/refs/stash`) is a local LIFO (Last-In, First-Out) stack of commit objects that temporarily records the dirty state of your Working Directory and Index without making formal commits on your active branch.

Core stash commands and flags:
- `git stash push -u -m "<msg>"`: Stashes tracked changes AND untracked files (`-u` / `--include-untracked`) with a descriptive label.
- `git stash list`: Lists all stashes on the stack (`stash@{0}`, `stash@{1}`, etc.).
- `git stash show -p 'stash@{0}'`: Shows the full patch diff recorded in the stash.
- `git stash apply 'stash@{0}'`: Re-applies changes while leaving the stash on the stack.
- `git stash pop`: Re-applies changes and drops the top stash entry.
- `git stash branch <new-branch> 'stash@{0}'`: Creates and checks out a new branch starting from the commit where the stash was created, applies the stashed changes, and drops the stash if successful.

---

## The "Break" Scenario
An engineer is midway through refactoring a background worker (`worker.py`) and has created a local configuration file (`secrets.local.json`). An urgent production hotfix arrives on `main`. The engineer cannot commit incomplete WIP code, but cannot switch branches with conflicting uncommitted files.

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
1. Initialize the sandbox repository and inspect the dirty working directory containing modified tracked files and untracked config files.
2. Push all changes onto the stash stack with untracked files included: `git stash push -u -m "wip: async worker refactor and local config"`.
3. Verify that `git status` reports a clean working tree.
4. Inspect the stash stack and review the stored patch diff using `git stash show -p 'stash@{0}'`.
5. Apply and commit the urgent production hotfix on `main`.
6. Restore the stashed work cleanly into an isolated feature branch: `git stash branch feat/async-worker 'stash@{0}'`.
7. Verify that both the tracked edits in `worker.py` and untracked `secrets.local.json` are restored.
8. Verify that `git stash list` is now empty.

---

## Commands Executed
```bash
# 1. Inspect dirty status
git status

# 2. Stash tracked and untracked modifications
git stash push -u -m "wip: async worker refactor and local config"
git status

# 3. Inspect stash entry and diff
git stash list
git stash show -p 'stash@{0}'

# 4. Commit urgent hotfix on main
# [Edit service.config.json]
git commit -am "fix(config): bump patch version for urgent hotfix"

# 5. Branch directly from stash
git stash branch feat/async-worker 'stash@{0}'

# 6. Verify restored files and empty stash list
git status
cat worker.py
cat secrets.local.json
git stash list
```

---

## Expected Result
- `git stash push -u` cleans both tracked modifications and untracked files from the working directory.
- Stashes are viewable via `git stash list`.
- `git stash branch` creates a new branch, applies stashed modifications, and drops the stash automatically.

---

## Actual Observed Output
```text
=== 1. DIRTY WORKING DIRECTORY STATE ===
On branch main
Changes not staged for commit:
  (use "git add <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
	modified:   worker.py

Untracked files:
  (use "git add <file>..." to include in what will be committed)
	secrets.local.json

no changes added to commit (use "git add" and/or "git commit -a")

=== 2. STASHING WITH UNTRACKED FILES (-u) ===
Saved working directory and index state On main: wip: async worker refactor and local config
On branch main
nothing to commit, working tree clean

=== 3. INSPECTING STASH LIST & DIFF ===
stash@{0}: On main: wip: async worker refactor and local config
diff --git a/worker.py b/worker.py
index 2d9594f..b787ee8 100644
--- a/worker.py
+++ b/worker.py
@@ -1,2 +1,3 @@
  def process_job(job_id):
-    print(f'Processing {job_id}')
+    # WIP: adding async task queue logic
+    print(f'Async worker processing {job_id}')

=== 4. SIMULATING URGENT PRODUCTION HOTFIX ON MAIN ===
[main bda7ba4] fix(config): bump patch version for urgent hotfix
 1 file changed, 1 insertion(+), 1 deletion(-)
bda7ba4 fix(config): bump patch version for urgent hotfix
44e8817 feat: initial worker baseline

=== 5. RESTORING WORK VIA 'git stash branch' ===
Switched to a new branch 'feat/async-worker'
On branch feat/async-worker
Changes not staged for commit:
  (use "git add <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
	modified:   worker.py

Untracked files:
  (use "git add <file>..." to include in what will be committed)
	secrets.local.json

no changes added to commit (use "git add" and/or "git commit -a")
Dropped stash@{0} (da623e387867f363cf5ac2d23665ee89b9faeeec)
feat/async-worker
def process_job(job_id):
    # WIP: adding async task queue logic
    print(f'Async worker processing {job_id}')
{"api_key": "EXAMPLE_NOT_A_REAL_SECRET"}

=== 6. VERIFY STASH STACK IS EMPTY ===
```

---

## Recovery & Resolution
- **If a popped stash conflicts with new commits:** Git halts and keeps the stash on the stack. You can either resolve conflicts manually or abort and use `git stash branch <name>` to apply the stash on its original parent commit.
- **If a stash was accidentally dropped (`git stash drop`):** Recover the dangling stash commit hash using `git fsck --lost-found` and apply with `git stash apply <sha>` (see EXP-14).

---

## What I Learned
- By default, `git stash` ignores untracked files; always pass `-u` (`--include-untracked`) if new files were created.
- `git stash branch` is the most reliable way to avoid merge conflicts when applying an older stash to a repository whose `main` branch has moved forward significantly.
- Always quote `'stash@{0}'` in PowerShell to avoid parser errors with curly braces.

---

## Common Mistakes & Antipatterns
- **Accumulating dozens of unlabelled stashes:** Running `git stash` without `-m "<description>"` makes finding specific work on `git stash list` difficult.
- **Popping a stash onto a divergent branch:** Can cause unnecessary merge conflicts. Prefer creating a new branch directly from the stash with `git stash branch`.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
