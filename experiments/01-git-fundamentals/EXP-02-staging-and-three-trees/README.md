# EXP-02: Staging Area & The Three Trees Model

**Status:** 🟢 Verified  
**Category:** Fundamentals  
**Complexity:** Beginner  

---

## Objective
Demonstrate Git's Three Trees architecture by creating a state where the exact same file has simultaneous, distinct modifications across the Working Tree, the Staging Index, and the `HEAD` commit.

---

## Theoretical Background
Git maintains three distinct trees:
1. **`HEAD`**: The last committed snapshot on the active branch.
2. **Index (Staging Area)**: The proposed next commit snapshot stored in `.git/index`.
3. **Working Tree**: The local file system directory where files are actively edited.

Comparing these three trees reveals the precise purpose of Git diff flags:
- `git diff`: Compares **Working Tree vs. Staging Index** (unstaged modifications).
- `git diff --cached` (or `--staged`): Compares **Staging Index vs. HEAD** (staged changes ready for commit).
- `git diff HEAD`: Compares **Working Tree vs. HEAD** (all changes since last commit).

---

## The "Break" Scenario
A file (`app.py`) is committed at version 1.0. A change to version 1.1 is staged into the index with `git add`. Then, without committing, additional edits are made directly on disk in the working tree. This produces concurrent staged and unstaged diffs on the same file.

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
1. Initialize the sandbox repository and observe the initial commit baseline (`print('Version 1.0')`).
2. Update `app.py` to `print('Version 1.1 - Staged Change')` and stage it using `git add app.py`.
3. Append `print('Unstaged addition')` to `app.py` in the working directory without staging.
4. Run `git status` to observe `app.py` listed under both "Changes to be committed" and "Changes not staged for commit".
5. Run `git diff` to inspect the working tree vs. index difference.
6. Run `git diff --cached` to inspect the index vs. HEAD difference.
7. Run `git diff HEAD` to inspect the full difference across both stages.
8. Unstage the index changes using `git restore --staged app.py`.
9. Discard working tree changes using `git restore app.py`.
10. Confirm with `git status` that the working tree and index are clean.

---

## Commands Executed
```bash
# 1. Inspect simultaneous dual status
git status

# 2. Inspect unstaged changes (Working Tree vs Index)
git diff

# 3. Inspect staged changes (Index vs HEAD)
git diff --cached

# 4. Inspect total changes (Working Tree vs HEAD)
git diff HEAD

# 5. Recovery: Unstage changes from index
git restore --staged app.py
git status

# 6. Recovery: Discard working tree modifications
git restore app.py
git status
```

---

## Expected Result
- `git status` shows `app.py` modified twice (staged and unstaged).
- `git diff` shows only `+ print('Unstaged addition')`.
- `git diff --cached` shows `- print('Version 1.0')` and `+ print('Version 1.1 - Staged Change')`.
- `git diff HEAD` shows the full combined diff.
- `git restore --staged` moves changes back to unstaged.
- `git restore` resets the working tree back to the `HEAD` state.

---

## Actual Observed Output
```text
=== 1. GIT STATUS ===
On branch main
Changes to be committed:
  (use "git restore --staged <file>..." to unstage)
	modified:   app.py

Changes not staged for commit:
  (use "git add <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
	modified:   app.py


=== 2. GIT DIFF (Working Tree vs Index) ===
diff --git a/app.py b/app.py
index aa1b551..d5b4510 100644
--- a/app.py
+++ b/app.py
@@ -1,2 +1,3 @@
  def main():
     print('Version 1.1 - Staged Change')
+    print('Unstaged addition')

=== 3. GIT DIFF --CACHED (Index vs HEAD) ===
diff --git a/app.py b/app.py
index 360f5fa..aa1b551 100644
--- a/app.py
+++ b/app.py
@@ -1,2 +1,2 @@
  def main():
-    print('Version 1.0')
+    print('Version 1.1 - Staged Change')

=== 4. GIT DIFF HEAD (Working Tree vs HEAD) ===
diff --git a/app.py b/app.py
index 360f5fa..d5b4510 100644
--- a/app.py
+++ b/app.py
@@ -1,2 +1,3 @@
  def main():
-    print('Version 1.0')
+    print('Version 1.1 - Staged Change')
+    print('Unstaged addition')

=== 5. RECOVERY: UNSTAGE & RESTORE ===
On branch main
Changes not staged for commit:
  (use "git add <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
	modified:   app.py

no changes added to commit (use "git add" and/or "git commit -a")
On branch main
nothing to commit, working tree clean
```

---

## Recovery & Resolution
Using modern Git restore commands:
- `git restore --staged <file>` safely removes changes from the index without overwriting disk contents.
- `git restore <file>` resets the file content on disk back to the last committed `HEAD` state.

---

## What I Learned
- `git add` copies files into the object database as blobs immediately and updates `.git/index`, capturing a snapshot at the moment `add` was executed.
- Modifying a file after `git add` leaves the staged blob unchanged while the file on disk diverges.
- Modern `git restore` replaces the overloaded older command `git checkout -- <file>` and `git reset HEAD <file>`.

---

## Common Mistakes & Antipatterns
- **Assuming `git commit` commits everything on disk:** Running `git commit` only commits what is staged in `.git/index`. Unstaged changes remain uncommitted on disk.
- **Using `git checkout -- <file>`:** `git restore` is the modern, unambiguous porcelain command for discarding changes.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
