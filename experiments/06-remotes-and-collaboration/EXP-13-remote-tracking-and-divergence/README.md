# EXP-13: Remote Tracking & Branch Divergence (Fetch vs Pull & Upstream Sync)

**Status:** 🟢 Verified  
**Category:** Remotes & Collaboration  
**Complexity:** Intermediate  

---

## Objective
Demystify remote-tracking branches (`refs/remotes/origin/main` vs `refs/heads/main`), upstream configuration (`-u` / `--set-upstream`), investigate branch divergence ("Your branch and 'origin/main' have diverged"), and compare `git fetch` + `git merge` versus `git pull --rebase`.

---

## Theoretical Background
In Git, remote repositories do not automatically push changes to your machine. Instead, Git uses a two-tier model:

1. **Remote-Tracking Branches (`refs/remotes/origin/<branch>`)**:
   - Local, read-only cached references that record the state of the remote branch the last time you communicated with the server.
   - `git status` compares your local branch (`refs/heads/main`) against this local cached ref (`refs/remotes/origin/main`).

2. **`git fetch` vs `git pull`**:
   - `git fetch origin`: Connects to the remote, downloads any new objects into `.git/objects/`, and updates `refs/remotes/origin/*`. It **never modifies** your local files or local branch pointers.
   - `git pull origin <branch>`: Runs `git fetch` followed immediately by `git merge origin/<branch>`. If histories diverged, it creates a noisy merge commit.
   - `git pull --rebase origin <branch>`: Runs `git fetch` followed by `git rebase origin/<branch>`, replaying local commits on top of the remote tip to maintain a linear history.

3. **Divergence Range Inspection**:
   - `git log main..origin/main`: Shows commits on the remote that you do not have locally (incoming).
   - `git log origin/main..main`: Shows local commits not yet pushed to the remote (outgoing).

---

## The "Break" Scenario
Two developers (`local-dev-1` and `local-dev-2`) clone from a central bare remote repository. Developer 1 pushes a new feature commit to `main`. Meanwhile, Developer 2 creates a local commit without pulling. When Developer 2 runs `git fetch`, Git detects branch divergence.

---

## Prerequisites
- Git `>= 2.40`
- PowerShell on Windows or Bash on Linux/macOS

---

## Setup
```powershell
./setup.ps1
cd sandbox/local-dev-2
```

---

## Step-by-Step Procedure
1. Initialize the simulated remote environment with two local clone directories (`local-dev-1` and `local-dev-2`).
2. In `local-dev-2`, inspect tracking branches: `git branch -vv`.
3. Notice that `git status` incorrectly thinks the branch is ahead (because the remote tracking cache has not been fetched yet).
4. Update the remote cache using `git fetch origin`.
5. Run `git status` to observe the divergence warning: "Your branch and 'origin/main' have diverged, and have 1 and 1 different commits each".
6. Inspect the incoming and outgoing commit diffs using double-dot range notation: `main..origin/main` vs `origin/main..main`.
7. Reconcile divergence cleanly: `git pull --rebase origin main`.
8. Inspect `git log --graph --oneline` to verify a clean linear DAG.
9. Push the reconciled commits cleanly to the remote with `git push origin main`.

---

## Commands Executed
```bash
# 1. Inspect remote configuration & tracking state
git remote -v
git branch -vv

# 2. Update remote tracking cache without modifying working files
git fetch origin
git status

# 3. Query incoming vs outgoing commits
git log --oneline main..origin/main   # Incoming from remote
git log --oneline origin/main..main   # Outgoing local commits

# 4. Rebase local commits on top of remote tip
git pull --rebase origin main

# 5. Verify linear DAG & push cleanly
git log --graph --oneline -n 4
git push origin main
```

---

## Expected Result
- `git fetch` updates `origin/main` without altering local files.
- `git status` reports divergence when both local and remote have independent commits.
- `git pull --rebase` replays local commits on top of incoming remote commits without creating merge commits.

---

## Actual Observed Output
```text
=== 1. REMOTE CONFIGURATION & TRACKING BRANCHES ===
origin	C:/Users/mamid/OneDrive/Documents/Anti Gravity/New folder/experiments/06-remotes-and-collaboration/EXP-13-remote-tracking-and-divergence/sandbox/remote.git (fetch)
origin	C:/Users/mamid/OneDrive/Documents/Anti Gravity/New folder/experiments/06-remotes-and-collaboration/EXP-13-remote-tracking-and-divergence/sandbox/remote.git (push)
* main b19dbce [origin/main: ahead 1] feat(logger): add dev2 local logger utility

=== 2. LOCAL STATUS BEFORE FETCH (Unaware of remote changes) ===
On branch main
Your branch is ahead of 'origin/main' by 1 commit.

=== 3. FETCHING FROM REMOTE (Updating origin/main cache) ===
From C:/Users/mamid/OneDrive/Documents/Anti Gravity/New folder/experiments/06-remotes-and-collaboration/EXP-13-remote-tracking-and-divergence/sandbox/remote
   57d3895..55dcf8e  main       -> origin/main
On branch main
Your branch and 'origin/main' have diverged,
and have 1 and 1 different commits each, respectively.
  (use "git pull" if you want to integrate the remote branch with yours)

=== 4. INSPECTING DIVERGENT COMMIT RANGES ===
--- Commits on Remote but not Local (main..origin/main) ---
55dcf8e feat(auth): add dev1 remote auth service

--- Commits on Local but not Remote (origin/main..main) ---
b19dbce feat(logger): add dev2 local logger utility

=== 5. RESOLVING DIVERGENCE VIA 'git pull --rebase' ===
From C:/Users/mamid/OneDrive/Documents/Anti Gravity/New folder/experiments/06-remotes-and-collaboration/EXP-13-remote-tracking-and-divergence/sandbox/remote
 * branch            main       -> FETCH_HEAD
Rebasing (1/1)Successfully rebased and updated refs/heads/main.
On branch main
Your branch is ahead of 'origin/main' by 1 commit.

* 450b1e6 feat(logger): add dev2 local logger utility
* 55dcf8e feat(auth): add dev1 remote auth service
* 57d3895 feat: initial remote repository baseline

=== 6. PUSHING CLEAN REBASED COMMITS TO REMOTE ===
To C:/Users/mamid/OneDrive/Documents/Anti Gravity/New folder/experiments/06-remotes-and-collaboration/EXP-13-remote-tracking-and-divergence/sandbox/remote.git
   55dcf8e..450b1e6  main -> main
On branch main
Your branch is up to date with 'origin/main'.
```

---

## Recovery & Resolution
- If an ongoing rebase during `git pull --rebase` encounters conflicts, resolve the conflicted files, stage them with `git add <file>`, and run `git rebase --continue`.
- To abort the rebase and return to pre-pull state: `git rebase --abort`.

---

## What I Learned
- `git status` only reports comparisons against your *local cache* of the remote (`origin/main`). Running `git fetch` is required to discover what collaborators have pushed.
- Using `git pull --rebase` prevents unnecessary "Merge branch 'main' of ..." merge bubble commits from polluting repository history.
- Double-dot syntax (`A..B`) is a powerful inspection tool for auditing exactly what changes will be integrated prior to running merges or rebases.

---

## Common Mistakes & Antipatterns
- **Relying on standard `git pull` without rebase:** Creates endless recursive merge commits in team repositories whenever two developers push concurrently.
- **Force pushing (`git push --force`) when diverged:** Overwrites and destroys commits pushed by collaborators on the remote branch.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
