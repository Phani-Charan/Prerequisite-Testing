# EXP-04: Interactive Rebase & Commit Hygiene

**Status:** 🟢 Verified  
**Category:** History Manipulation  
**Complexity:** Intermediate  

---

## Objective
Demonstrate how to polish a noisy, unstructured branch history into atomic, clean commits prior to opening a pull request using `git rebase -i` actions (`pick`, `fixup`, `squash`, `reword`, and `drop`).

---

## Theoretical Background
Interactive rebasing allows an engineer to rewrite local, unpushed Git history. During an interactive rebase, Git creates a temporary todo list of commits to replay onto the base commit:
- **`pick`**: Keep the commit as is.
- **`reword`**: Keep the commit changes but edit the commit message.
- **`edit`**: Pause rebase execution to amend files or make additional commits.
- **`squash`**: Combine the commit into the previous commit and concatenate commit messages.
- **`fixup`**: Combine the commit into the previous commit while discarding the current commit's log message.
- **`drop`**: Delete the commit and its changes completely from history.

> **Golden Rule of Rebasing:** Never rebase commits that have been pushed to a shared public branch. Only rebase private local feature branches.

---

## The "Break" Scenario
A feature branch (`feat/auth-service`) contains four disorganized commits: an initial scaffold commit with a typo in the function name, a fix commit correcting the typo, an unneeded WIP debug log commit, and a completion commit.

---

## Prerequisites
- Git `>= 2.40`
- PowerShell on Windows or Bash on Linux/macOS
- Python 3.x (used here to script non-interactive test execution)

---

## Setup
```powershell
./setup.ps1
cd sandbox
```

---

## Step-by-Step Procedure
1. Initialize the sandbox repository and observe the initial baseline commit.
2. Inspect the 4 unorganized commits on `feat/auth-service` using `git log --oneline -n 5`.
3. Launch interactive rebase targeting the 4 feature commits: `git rebase -i HEAD~4`.
4. In the rebase todo list:
   - Mark the typo fix as `fixup` into the scaffold commit.
   - Mark the WIP debug print as `fixup` into the scaffold commit.
   - Mark the final token validation logic as `squash` to combine into a unified feature commit.
5. Provide a clean, conventional commit message: `feat(auth): implement token authentication service`.
6. Inspect `git log --oneline` to verify the 4 disorganized commits are consolidated into 1 clean atomic commit.
7. Confirm file integrity in `service.py` and verify `git status` is clean.

---

## Commands Executed
```bash
# 1. Inspect unorganized history
git log --oneline -n 5

# 2. Interactive rebase over the last 4 commits
git rebase -i HEAD~4

# 3. Inside the rebase todo list, configure actions:
# pick 930889e feat(auth): add login scaffold
# fixup e4bccdb fix: typo in function name
# fixup 35fb374 wip: temporary debug print
# squash db9b5c4 feat(auth): complete token validation logic

# 4. Verify clean rewritten history
git log --oneline -n 5
```

---

## Expected Result
- The four fragmented commits are squashed and fixed up into a single cohesive commit.
- The new commit SHA is different from previous SHAs (new immutable commit object created).
- `service.py` contains the complete, correct authentication logic.

---

## Actual Observed Output
```text
=== 1. UNORGANIZED COMMIT LOG (Before Rebase) ===
db9b5c4 feat(auth): complete token validation logic
35fb374 wip: temporary debug print
e4bccdb fix: typo in function name
930889e feat(auth): add login scaffold
b36f25d feat: initial service baseline

=== 2. PERFORMING SCRIPTED INTERACTIVE REBASE (fixup & squash) ===
Rebasing (2/4)Rebasing (3/4)Rebasing (4/4)[detached HEAD 3b2539b] feat(auth): implement token authentication service
 Date: Wed Aug 19 17:20:02 2026 +0530
 1 file changed, 3 insertions(+)
Successfully rebased and updated refs/heads/feat/auth-service.

=== 3. CLEAN ATOMIC COMMIT LOG (After Rebase) ===
3b2539b feat(auth): implement token authentication service
b36f25d feat: initial service baseline

=== 4. VERIFYING WORKING FILE INTEGRITY ===
def init_service():
    return {'status': 'ok'}

def login_user(u, p):
    return {'token': 'DEMO_TOKEN_NOT_REAL'}
On branch feat/auth-service
nothing to commit, working tree clean
```

---

## Recovery & Resolution
- **Aborting a Rebase:** If a rebase encounters unexpected conflicts or an error occurs during commit replay, running `git rebase --abort` immediately rolls back the branch to the exact pre-rebase state.
- **Recovering Pre-Rebase Commits:** If a rebase was finished mistakenly, the original pre-rebase commit SHAs can be retrieved from `git reflog` (e.g. `git reset --hard HEAD@{1}`).

---

## What I Learned
- Interactive rebase creates completely new commit objects with new timestamps and parent SHAs; it does not edit existing commit objects in place.
- Using `fixup` is preferable to `squash` when squashing small typos or formatting fixes because it automatically discards noisy commit messages without prompting.
- Atomic commits improve code review clarity and make future `git bisect` or `git revert` operations clean and surgical.

---

## Common Mistakes & Antipatterns
- **Rebasing pushed public branches:** Force-pushing rewritten history to a shared branch breaks collaborator clones.
- **Dropping a commit that subsequent commits depend on:** Using `drop` on a commit will cause conflicts in downstream commits if they modify the same lines.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
