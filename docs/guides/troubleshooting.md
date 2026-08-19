# Git Forensic Troubleshooting & Disaster Recovery Playbook

This playbook provides actionable, step-by-step procedures for recovering from common Git emergencies and unexpected states.

---

## 1. Accidental `git reset --hard` (Lost Recent Commits)

### The Problem
You ran `git reset --hard HEAD~N` or reset to the wrong commit, wiping out your recent commits from the branch tip.

### The Recovery Procedure
1. Inspect the reference log for your HEAD movements:
   ```bash
   git reflog
   ```
2. Identify the commit SHA immediately prior to the reset (e.g. `HEAD@{1}` or `7a8b9c0`).
3. Restore the branch pointer to that commit:
   ```bash
   git reset --hard HEAD@{1}
   ```
   *Alternatively, create a rescue branch without modifying current state:*
   ```bash
   git branch rescue-branch HEAD@{1}
   ```

---

## 2. Accidental Branch Deletion (`git branch -D`)

### The Problem
You force-deleted a local branch containing commits that were never pushed or merged upstream.

### The Recovery Procedure
1. Search the reflog for the last checkout or commit on that branch:
   ```bash
   git reflog | grep "checkout: moving from <deleted-branch-name>"
   ```
   *(Or search for the commit message in `git reflog`)*
2. Note the commit hash where the branch was pointing.
3. Re-create the branch from that commit:
   ```bash
   git branch <deleted-branch-name> <commit-sha>
   ```

---

## 3. Stuck in a Failed or Confusing Merge / Rebase

### The Problem
You are midway through a merge conflict or interactive rebase and want to abort completely and return to the pre-operation state.

### The Recovery Procedure
- **To abort a merge:**
  ```bash
  git merge --abort
  ```
- **To abort an ongoing rebase:**
  ```bash
  git rebase --abort
  ```
- **To abort a cherry-pick:**
  ```bash
  git cherry-pick --abort
  ```

---

## 4. Recovering a Dropped Stash or Dangling Blobs

### The Problem
You accidentally ran `git stash drop` or lost uncommitted code that was stashed.

### The Recovery Procedure
1. Run a filesystem check to list dangling objects:
   ```bash
   git fsck --lost-found
   ```
2. Inspect the dangling commit objects:
   ```bash
   git log --graph --oneline $(git fsck --no-reflogs | awk "/dangling commit/ {print \$3}")
   ```
3. Once you identify the stash commit SHA, apply or branch from it:
   ```bash
   git stash apply <stash-commit-sha>
   ```

---

## 5. Recovering from Detached HEAD State

### The Problem
You checked out a specific commit (`git checkout <sha>`) and made new commits. Git warned that you are in a detached HEAD state.

### The Recovery Procedure
1. Do not switch branches yet (or your new commits will become unreferenced).
2. Create and switch to a new branch pointing to your current detached commit:
   ```bash
   git switch -c feature/rescued-work
   ```
3. Verify your commits are now safely attached to the new branch:
   ```bash
   git log --oneline -n 5
   ```
