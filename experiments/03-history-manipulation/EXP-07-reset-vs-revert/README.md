# EXP-07: Reset vs Revert (Soft, Mixed, Hard & Merge Reverts)

**Status:** 🟢 Verified  
**Category:** History Manipulation  
**Complexity:** Intermediate  

---

## Objective
Demonstrate the operational and architectural differences between modifying local unpushed pointers with `git reset` (`--soft`, `--mixed`, `--hard`) and making safe, public-friendly undo operations using `git revert` (including reverting 2-parent merge commits via `-m 1`).

---

## Theoretical Background
Understanding when to use `reset` versus `revert` is a core engineering rule:

1. **`git reset` (Private History Mutation)**:
   - Moves the active branch ref pointer backwards in the DAG.
   - `--soft`: Moves `HEAD` only. Leaves all file changes staged in `.git/index`.
   - `--mixed` (default): Moves `HEAD` and resets the index. Leaves file changes unstaged in the Working Tree.
   - `--hard`: Moves `HEAD`, resets the index, and discards all changes in the Working Tree.
   - *Rule:* Never `reset` commits that exist on a shared/public remote branch without coordinating with team members.

2. **`git revert` (Public History Preservation)**:
   - Creates a **brand new commit** that applies the exact mathematical inverse of a previous commit.
   - Safe for public, shared branches because it preserves the linear append-only history.
   - **Reverting a Merge Commit (`-m 1`)**: Merge commits have two parents. You must specify `-m 1` to tell Git which parent branch is the "mainline" to keep.

---

## The "Break" Scenario
A repository contains a baseline app with Stripe payments, an unstable crypto payment commit, and a merged broken feature module (`buggy.js`). We must safely undo the merge and crypto commit publicly, and then demonstrate how `reset` manipulates the three trees locally.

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
1. Initialize the sandbox repository and inspect the DAG containing normal commits and a merge commit.
2. Revert the 2-parent merge commit using `git revert -m 1 <merge-sha>`.
3. Verify that `buggy.js` was cleanly removed while preserving the merge commit in history.
4. Revert the single unstable crypto commit using `git revert <crypto-sha>`.
5. Inspect `app.js` to confirm `CRYPTO_KEY` was cleanly removed.
6. Demonstrate `git reset --soft HEAD~1` and inspect `git status` to verify changes are in the staging index.
7. Demonstrate `git reset --mixed HEAD~1` and inspect `git status` to verify changes are in the working tree.
8. Demonstrate `git reset --hard HEAD` to return to a clean working state.

---

## Commands Executed
```bash
# 1. Revert merge commit specifying mainline parent
mergeSha=$(git rev-parse HEAD)
git revert --no-edit -m 1 $mergeSha

# 2. Revert individual commit
cryptoSha=$(git rev-parse HEAD~2)
git revert --no-edit $cryptoSha

# 3. Soft Reset (moves HEAD, keeps staged in index)
git reset --soft HEAD~1
git status
git diff --cached

# 4. Mixed Reset (moves HEAD, unstages to working tree)
git reset --mixed HEAD~1
git status
git diff

# 5. Hard Reset (moves HEAD, wipes working tree to clean state)
git reset --hard HEAD
```

---

## Expected Result
- `git revert -m 1` generates an inverse commit removing merged files without rewriting graph history.
- `git revert` removes specific commit modifications via an explicit commit.
- `--soft` preserves changes in the index (`Changes to be committed`).
- `--mixed` moves changes to the working tree (`Changes not staged for commit`).
- `--hard` returns the repository to a clean state matching the target commit.

---

## Actual Observed Output
```text
=== 1. INITIAL COMMIT LOG & DAG ===
*   9bf5c4d merge: integrate buggy feature branch
|\  
| * 0a24c7e feat(experimental): add buggy integration module
|/  
* 1eedc42 feat(crypto): add unstable crypto payment
* 13c7bd5 feat(payment): add stripe integration
* 2056101 feat: initial app baseline

=== 2. PUBLIC SAFE UNDO: REVERT MERGE COMMIT (git revert -m 1) ===
Reverting Merge Commit: 9bf5c4d8b33fb74e5984885314d5794858c18892
[main 33301c9] Revert "merge: integrate buggy feature branch"
 Date: Wed Aug 19 17:53:06 2026 +0530
 1 file changed, 1 deletion(-)
 delete mode 100644 buggy.js
33301c9 Revert "merge: integrate buggy feature branch"
9bf5c4d merge: integrate buggy feature branch
False

=== 3. PUBLIC SAFE UNDO: REVERT SINGLE COMMIT (git revert) ===
Reverting Crypto Commit: 1eedc421302a742bbe22be95ec92ef5603153ebe
[main d4b9b6a] Revert "feat(crypto): add unstable crypto payment"
 Date: Wed Aug 19 17:53:06 2026 +0530
 1 file changed, 1 deletion(-)
d4b9b6a Revert "feat(crypto): add unstable crypto payment"
33301c9 Revert "merge: integrate buggy feature branch"
9bf5c4d merge: integrate buggy feature branch
export const APP_NAME = 'PaymentApp';
export const STRIPE_KEY = 'FAKE_KEY_FOR_DOCUMENTATION';

=== 4. PRIVATE HISTORY: RESET --SOFT ===
On branch main
Changes to be committed:
  (use "git restore --staged <file>..." to unstage)
	modified:   app.js

diff --git a/app.js b/app.js
index e778be3..3684b8b 100644
--- a/app.js
+++ b/app.js
@@ -1,3 +1,2 @@
  export const APP_NAME = 'PaymentApp';
  export const STRIPE_KEY = 'FAKE_KEY_FOR_DOCUMENTATION';
-export const CRYPTO_KEY = 'UNSTABLE_KEY_EXAMPLE_NOT_REAL';

=== 5. PRIVATE HISTORY: RESET --MIXED ===
Unstaged changes after reset:
M	app.js
D	buggy.js
On branch main
Changes not staged for commit:
  (use "git add/rm <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
	modified:   app.js
	deleted:    buggy.js

no changes added to commit (use "git add" and/or "git commit -a")

=== 6. PRIVATE HISTORY: RESET --HARD ===
HEAD is now at 9bf5c4d merge: integrate buggy feature branch
On branch main
nothing to commit, working tree clean
```

---

## Recovery & Resolution
- If an accidental `git reset --hard` occurs, recover the previous commit SHA using `git reflog` (see EXP-05).
- If a reverted merge needs to be reintroduced later, re-revert the revert commit: `git revert <revert-commit-sha>`.

---

## What I Learned
- `git revert` is an append-only operation that works seamlessly on shared branches without requiring force pushes.
- When reverting a merge commit, Git requires `-m <parent-number>` because a merge commit has multiple parents and Git must know which lineage to preserve.
- `git reset --soft` is useful for collapsing multiple commits locally into a single staging batch without touching working files on disk.

---

## Common Mistakes & Antipatterns
- **Omitting `-m 1` when reverting a merge commit:** Fails with `error: commit <sha> is a merge but no -m option was given`.
- **Using `git reset --hard` on shared public branches:** Rewrites commit history, causing merge divergence and push rejections for collaborators.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
