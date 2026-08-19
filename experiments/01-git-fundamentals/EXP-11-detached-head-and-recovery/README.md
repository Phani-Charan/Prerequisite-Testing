# EXP-11: Detached HEAD State & Headless Commit Recovery

**Status:** 🟢 Verified  
**Category:** Fundamentals  
**Complexity:** Intermediate  

---

## Objective
Demystify Git's **Detached HEAD** state, investigate how Git references differ when `HEAD` points directly to a commit SHA rather than a branch reference, intentionally create unreferenced (dangling) commits, and perform forensic recovery using `git reflog` and branch pointers.

---

## Theoretical Background
In Git, `HEAD` is the symbolic pointer that determines what you currently have checked out:
- **Attached HEAD:** `.git/HEAD` contains a symbolic reference string (e.g. `ref: refs/heads/main`). When you create a commit, Git creates the new commit object and advances the branch pointer that `HEAD` references.
- **Detached HEAD:** `.git/HEAD` contains a direct 40-character commit SHA (e.g. `c8d0d32...`). This occurs whenever you run `git checkout <commit-sha>`, `git checkout <tag>`, or checkout a remote branch directly.
- When you commit in a detached HEAD state, `HEAD` advances to the new commit, but **no branch ref points to it**.
- If you subsequently checkout another branch (`git checkout main`), the detached commits lose their reference pointer and become "orphaned" or "dangling". They will eventually be purged by Git garbage collection (`git gc`) unless attached to a named branch.

---

## The "Break" Scenario
An engineer checks out a historical commit (`HEAD~2`) to test an older version, makes two experimental bugfix commits directly in the detached state, and then switches back to `main` without creating a branch. Git issues a warning that two commits were left behind.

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
1. Initialize the sandbox repository and inspect `.git/HEAD` to verify the attached state (`ref: refs/heads/main`).
2. Check out the historical baseline commit using `git checkout HEAD~2`.
3. Inspect `.git/HEAD` and observe that it now contains a direct commit SHA.
4. Make two new experimental commits directly in the detached HEAD state.
5. Inspect `git log --oneline` to verify the detached commits are active on `HEAD`.
6. Switch back to the `main` branch: `git checkout main`.
7. Observe Git's warning that commits were left behind, and verify that `git log` on `main` does not show the experimental commits.
8. Query `git reflog` to locate the tip commit SHA of the detached sequence (`HEAD@{1}`).
9. Recover the orphaned commits by attaching them to a new named branch: `git branch feat/rescued-detached-work 'HEAD@{1}'`.
10. Verify that `feat/rescued-detached-work` contains the entire restored commit chain.

---

## Commands Executed
```bash
# 1. Inspect attached HEAD
cat .git/HEAD
git status

# 2. Enter detached HEAD
git checkout HEAD~2
cat .git/HEAD

# 3. Commit in detached HEAD
# [Make changes to app.js]
git commit -am "feat(exp): detached experimental branch point 1"
git commit -am "feat(exp): detached experimental branch point 2"
git log --oneline -n 3

# 4. Switch away and orphan commits
git checkout main
git log --oneline -n 3

# 5. Forensic recovery via reflog
git reflog -n 5
git branch feat/rescued-detached-work 'HEAD@{1}'
git log --oneline feat/rescued-detached-work -n 4
```

---

## Expected Result
- `.git/HEAD` changes from a symbolic ref to a raw commit hash.
- Switching to `main` orphans the commits from standard branch views.
- `git branch <name> 'HEAD@{1}'` safely points a new branch ref at the orphaned commit tip.

---

## Actual Observed Output
```text
=== 1. ATTACHED HEAD STATE (.git/HEAD references a branch) ===
ref: refs/heads/main
On branch main
nothing to commit, working tree clean

=== 2. ENTERING DETACHED HEAD STATE ===
Note: switching to 'HEAD~2'.

You are in 'detached HEAD' state. You can look around, make experimental
changes and commit them, and you can discard any commits you make in this
state without impacting any branches by switching back to a branch.

HEAD is now at c8d0d32 feat: release version 1.0 baseline
c8d0d32f3e0235446c22179e7bcaadd5874e4475
HEAD detached at c8d0d32
nothing to commit, working tree clean

=== 3. MAKING COMMITS IN DETACHED HEAD STATE ===
[detached HEAD 28a5091] feat(exp): detached experimental branch point 1
 1 file changed, 1 insertion(+), 1 deletion(-)
[detached HEAD 8aedf78] feat(exp): detached experimental branch point 2
 1 file changed, 1 insertion(+), 1 deletion(-)
8aedf78 feat(exp): detached experimental branch point 2
28a5091 feat(exp): detached experimental branch point 1
c8d0d32 feat: release version 1.0 baseline

=== 4. ORPHANING COMMITS BY SWITCHING TO MAIN ===
Warning: you are leaving 2 commits behind, not connected to
any of your branches:

  8aedf78 feat(exp): detached experimental branch point 2
  28a5091 feat(exp): detached experimental branch point 1

If you want to keep them by creating a new branch, this may be a good time
to do so with:

 git branch <new-branch-name> 8aedf78

Switched to branch 'main'
be99e00 feat: implement payment gateway
c826425 feat: implement user authentication
c8d0d32 feat: release version 1.0 baseline

=== 5. FORENSIC RECOVERY VIA REFLOG ===
be99e00 HEAD@{0}: checkout: moving from 8aedf78b1467770a40da0ea3331a7e5cc7368738 to main
8aedf78 HEAD@{1}: commit: feat(exp): detached experimental branch point 2
28a5091 HEAD@{2}: commit: feat(exp): detached experimental branch point 1
c8d0d32 HEAD@{3}: checkout: moving from main to HEAD~2
be99e00 HEAD@{4}: commit: feat: implement payment gateway

8aedf78 feat(exp): detached experimental branch point 2
28a5091 feat(exp): detached experimental branch point 1
c8d0d32 feat: release version 1.0 baseline
```

---

## Recovery & Resolution
- **Immediate Recovery:** If still on the detached commit, create a branch before switching: `git switch -c <new-branch>`.
- **Post-Switch Recovery:** If you switched away, query `git reflog`, identify the detached commit SHA (`HEAD@{1}`), and create a named branch: `git branch <new-branch> 'HEAD@{1}'`.

---

## What I Learned
- Detached HEAD is not an error; it is an intentional Git feature allowing inspection of any historical commit without creating temporary branches.
- Commits made in detached HEAD are fully valid commit objects stored in `.git/objects/`.
- Git's `reflog` tracks all movements of `HEAD`, ensuring that even unreferenced commits remain recoverable for at least 30 days before garbage collection runs.

---

## Common Mistakes & Antipatterns
- **Panicking when seeing "detached HEAD" warning:** The warning is informational. Work is only lost if you switch away and never attach a branch pointer before `git gc` runs.
- **Forgetting to create a branch before switching back to `main`:** Always run `git switch -c <branch-name>` if you decide to keep experimental work.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
