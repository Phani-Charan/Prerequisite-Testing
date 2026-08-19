# EXP-03: 3-Way Merge Conflicts & Resolution Mechanics

**Status:** 🟢 Verified  
**Category:** Branching & Merging  
**Complexity:** Intermediate  

---

## Objective
Demonstrate how Git executes a 3-way merge by finding a common ancestor base commit (`merge-base`), detecting conflicting line changes across divergent branches, interpreting conflict markers, aborting when necessary, and finalizing a 2-parent merge commit.

---

## Theoretical Background
When two branches diverge from a common ancestor commit, Git performs a **3-Way Merge**:
1. **Base Commit ($B$):** The lowest common ancestor commit on the DAG (`git merge-base branchA branchB`).
2. **Current Branch ($Ours / HEAD$):** The branch you are currently on.
3. **Incoming Branch ($Theirs / MERGE\_HEAD$):** The branch being merged into `HEAD`.

If the same line range was modified differently in both branches relative to $B$, Git cannot automatically determine the correct intent and halts with a **Merge Conflict**, inserting conflict markers:
```text
<<<<<<< HEAD (Ours)
[Modifications from current branch]
=======
[Modifications from incoming branch]
>>>>>>> branch-name (Theirs)
```

---

## The "Break" Scenario
Two feature branches (`feature/multiply` and `feature/divide`) branch off `main` from a baseline `calculator.py`. Both modify the same function implementation. `feature/multiply` is merged into `main`, and then attempting to merge `feature/divide` results in a direct merge conflict.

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
1. Initialize the sandbox repository and observe the initial addition commit.
2. Create and commit `feature/multiply` and `feature/divide` with overlapping line changes.
3. Merge `feature/multiply` into `main`.
4. Attempt `git merge feature/divide` and observe the conflict halt.
5. Inspect `git status` to observe `both modified: calculator.py`.
6. Inspect the conflict markers inside `calculator.py`.
7. Query the common ancestor SHA using `git merge-base HEAD feature/divide`.
8. Test the emergency abort mechanism: `git merge --abort` and verify `main` is clean.
9. Re-trigger `git merge feature/divide`.
10. Edit `calculator.py` to resolve the conflict by combining both operations.
11. Stage the resolved file with `git add calculator.py` and commit with `git commit`.
12. Inspect `git log --graph --oneline` to verify the resulting 2-parent merge commit.

---

## Commands Executed
```bash
# 1. Inspect conflict state
git status

# 2. Inspect conflict markers
cat calculator.py

# 3. Identify the common merge ancestor
mergeBase=$(git merge-base HEAD feature/divide)
git log -n 1 --oneline $mergeBase

# 4. Test merge abort
git merge --abort
git status

# 5. Re-run merge and resolve
git merge feature/divide
# [Edit calculator.py to resolve conflict]
git add calculator.py
git commit -m "fix(merge): resolve conflict by supporting multi-operation calculator"

# 6. Verify DAG merge topology
git log --graph --oneline -n 5
```

---

## Expected Result
- `git status` flags `both modified: calculator.py` with `Unmerged paths`.
- `git merge --abort` resets the working tree back to the pre-merge state.
- After resolving and committing, `git log --graph` shows a merge commit with two distinct parent branches converging.

---

## Actual Observed Output
```text
=== 1. GIT STATUS (Conflict State) ===
On branch main
You have unmerged paths.
  (fix conflicts and run "git commit")
  (use "git merge --abort" to abort the merge)

Unmerged paths:
  (use "git add <file>..." to mark resolution)
	both modified:   calculator.py

no changes added to commit (use "git add" and/or "git commit -a")

=== 2. CONFLICT MARKER INSPECTION ===
def calculate(a, b):
<<<<<<< HEAD
    # Multiplication operation
    return a * b
=======
    # Division operation
    return a / b
>>>>>>> feature/divide

=== 3. COMMON ANCESTOR (merge-base) ===
Common Ancestor SHA: ce893d31fd29c7ddf0e8c293c03ce467fd3e54ea
ce893d3 feat: initial addition calculation

=== 4. TESTING MERGE ABORT ===
On branch main
nothing to commit, working tree clean

=== 5. RE-TRIGGER MERGE & RESOLVE ===
Auto-merging calculator.py
CONFLICT (content): Merge conflict in calculator.py
Automatic merge failed; fix conflicts and then commit the result.
[main 9aefdd8] fix(merge): resolve conflict by supporting multi-operation calculator
On branch main
nothing to commit, working tree clean

=== 6. VERIFY DAG GRAPH WITH TWO PARENTS ===
*   9aefdd8 fix(merge): resolve conflict by supporting multi-operation calculator
|\  
| * 08d6d9a feat: implement division
* | ccea6eb feat: implement multiplication
|/  
* ce893d3 feat: initial addition calculation
```

---

## Recovery & Resolution
- **Emergency rollback:** `git merge --abort` safely disposes of the conflicted in-memory state and returns `HEAD` and working files to their pre-merge condition.
- **Resolution:** Remove conflict markers (`<<<<<<<`, `=======`, `>>>>>>>`), synthesize the correct business logic, stage with `git add`, and finalize the merge with `git commit`.

---

## What I Learned
- Git conflicts occur because two commits modified the same lines relative to their common ancestor (`git merge-base`).
- Merge commits are special in Git because they possess two parent commit SHAs (`Parent: ccea6eb` and `Parent: 08d6d9a`).
- `git merge --abort` is the standard, safe escape hatch whenever a merge conflict becomes too complex or was initiated by mistake.

---

## Common Mistakes & Antipatterns
- **Committing with conflict markers left inside:** Accidentally staging and pushing code containing `<<<<<<<` or `>>>>>>>` markers.
- **Blindly choosing `--ours` or `--theirs`:** Using `git checkout --ours/--theirs` without inspecting whether code from both branches was needed.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
