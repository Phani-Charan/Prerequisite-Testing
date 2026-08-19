# EXP-10: Git Worktrees (Concurrent Multi-Branch Development without Stash Overhead)

**Status:** 🟢 Verified  
**Category:** Isolation & Work-in-Progress  
**Complexity:** Advanced  

---

## Objective
Demonstrate how to develop, test, and commit on multiple Git branches simultaneously using **Git Worktrees** (`git worktree add`, `list`, `remove`, `prune`) in separate filesystem directories attached to a single `.git` repository, eliminating the need to stash, clean, or switch branches during multitasking.

---

## Theoretical Background
In standard Git workflows, a repository has exactly one Working Tree checked out at a time. Switching branches (`git checkout` / `git switch`) requires stashing or committing uncommitted changes and rewrites all files on disk.

**Git Worktrees** allow a single repository object database (`.git/objects/`) to support multiple independent Working Trees simultaneously:
- **Main Worktree:** The primary repository directory containing `.git/`.
- **Linked Worktrees:** Separate directories containing their own checked-out branch, `.git` pointer file (referencing `.git/worktrees/<name>`), staging index, and `HEAD`.
- Commits made in any worktree are immediately accessible across all other worktrees because they share the same object store.

---

## The "Break" Scenario
An engineer is deep in developing an architectural overhaul (`feat/new-api-v2`) in a large codebase. A production security vulnerability requires an immediate hotfix (`hotfix/critical-patch`). Instead of stashing local work, stopping local dev servers, and switching branches, the engineer opens a secondary linked worktree to develop, test, and merge the hotfix in parallel.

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
1. Initialize the sandbox repository and inspect the baseline commit on `main`.
2. Inspect the worktree list using `git worktree list`.
3. Create a linked worktree for `hotfix/critical-patch`: `git worktree add ../hotfix-worktree hotfix/critical-patch`.
4. Create a second linked worktree for `feat/new-api-v2`: `git worktree add ../feature-worktree feat/new-api-v2`.
5. Run `git worktree list` to observe all 3 active working trees simultaneously.
6. Navigate to `../hotfix-worktree`, implement the security fix, and commit.
7. Navigate to `../feature-worktree`, implement the API v2 upgrade, and commit.
8. Return to `../sandbox`, merge `hotfix/critical-patch` into `main`, and verify the update.
9. Remove the hotfix worktree after merging: `git worktree remove ../hotfix-worktree`.
10. Remove the feature worktree and prune administrative references: `git worktree remove ../feature-worktree` followed by `git worktree prune`.

---

## Commands Executed
```bash
# 1. List initial worktrees
git worktree list

# 2. Add linked worktrees for parallel branch work
git worktree add ../hotfix-worktree hotfix/critical-patch
git worktree add ../feature-worktree feat/new-api-v2

# 3. List all active concurrent worktrees
git worktree list

# 4. Work in hotfix worktree
cd ../hotfix-worktree
# [Apply fix in server.js]
git commit -am "fix(security): apply critical buffer overflow fix"

# 5. Work in feature worktree
cd ../feature-worktree
# [Update package.json]
git commit -am "feat(v2): upgrade architecture to v2.0.0"

# 6. Return to main, merge hotfix, and tear down worktrees
cd ../sandbox
git merge hotfix/critical-patch
git worktree remove ../hotfix-worktree
git worktree remove ../feature-worktree
git worktree prune
git worktree list
```

---

## Expected Result
- Multiple branches are checked out and active at the same time in different directories.
- Changes committed in linked worktrees are immediately visible to the main repository.
- `git worktree remove` and `prune` tear down the secondary worktree cleanly without affecting the branch history.

---

## Actual Observed Output
```text
=== 1. INITIAL WORKTREE LIST (Main only) ===
C:/Users/mamid/OneDrive/Documents/Anti Gravity/New folder/experiments/04-work-in-progress-and-isolation/EXP-10-git-worktrees/sandbox  29e38c3 [main]

=== 2. ADDING LINKED WORKTREES ===
Preparing worktree (checking out 'hotfix/critical-patch')
HEAD is now at 29e38c3 feat: initial API server baseline
Preparing worktree (checking out 'feat/new-api-v2')
HEAD is now at 29e38c3 feat: initial API server baseline

=== 3. CONCURRENT WORKTREE LIST ===
C:/Users/mamid/OneDrive/Documents/Anti Gravity/New folder/experiments/04-work-in-progress-and-isolation/EXP-10-git-worktrees/sandbox           29e38c3 [main]
C:/Users/mamid/OneDrive/Documents/Anti Gravity/New folder/experiments/04-work-in-progress-and-isolation/EXP-10-git-worktrees/feature-worktree  29e38c3 [feat/new-api-v2]
C:/Users/mamid/OneDrive/Documents/Anti Gravity/New folder/experiments/04-work-in-progress-and-isolation/EXP-10-git-worktrees/hotfix-worktree   29e38c3 [hotfix/critical-patch]

=== 4. WORKING CONCURRENTLY IN HOTFIX WORKTREE ===
hotfix/critical-patch
[hotfix/critical-patch 44a001c] fix(security): apply critical buffer overflow fix
 1 file changed, 1 insertion(+), 1 deletion(-)

=== 5. WORKING CONCURRENTLY IN FEATURE WORKTREE ===
feat/new-api-v2
[feat/new-api-v2 b7b1afb] feat(v2): upgrade architecture to v2.0.0
 1 file changed, 1 insertion(+), 1 deletion(-)

=== 6. RETURNING TO MAIN REPO, MERGING HOTFIX & PRUNING WORKTREE ===
Updating 29e38c3..44a001c
Fast-forward
 server.js | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)

=== 7. FINAL ACTIVE WORKTREES (After Complete Teardown) ===
C:/Users/mamid/OneDrive/Documents/Anti Gravity/New folder/experiments/04-work-in-progress-and-isolation/EXP-10-git-worktrees/sandbox           44a001c [main]
```

---

## Recovery & Resolution
- If a worktree directory is manually deleted from the filesystem without running `git worktree remove`, Git will show it as "prunable" on `git worktree list`. Running `git worktree prune` cleans up all orphaned administrative references.
- If Git refuses to checkout a branch because it is already checked out in another worktree (`fatal: 'branch' is already checked out`), inspect `git worktree list` to locate the active worktree directory.

---

## What I Learned
- Git enforces that a single branch can only be checked out in **one worktree at a time** to prevent index corruption.
- Worktrees share the `.git` store, saving disk space and network bandwidth compared to creating multiple full clones.
- Worktrees are ideal for long-running test suites, background build jobs, and concurrent PR reviews.

---

## Common Mistakes & Antipatterns
- **Attempting to checkout the same branch in two worktrees:** Results in `fatal: '<branch>' is already checked out at '<path>'`.
- **Deleting worktree folders manually without `git worktree prune`:** Leaves stale metadata in `.git/worktrees/`.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox, hotfix-worktree, feature-worktree -Recurse -Force
```
