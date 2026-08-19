# EXP-08: Cherry-Pick (Selective Commit Porting, Ranges & Conflict Handling)

**Status:** 🟢 Verified  
**Category:** History Manipulation  
**Complexity:** Intermediate  

---

## Objective
Demonstrate how to selectively backport individual bug fixes and feature patches from an experimental branch onto a production maintenance release branch using `git cherry-pick`, test range cherry-picks (`A..B`), and handle cherry-pick conflict aborts.

---

## Theoretical Background
`git cherry-pick <commit-sha>` applies the changes introduced by one or more existing commits and commits them as **new commit objects** onto the current active `HEAD`.

Key cherry-pick flags:
- `-x`: Automatically appends a standard audit line `(cherry picked from commit <sha>)` to the new commit message.
- `-n` (or `--no-commit`): Applies the changes to the working tree and staging index without creating a commit automatically.
- `--abort`: Safely cancels an interrupted/conflicted cherry-pick and restores `HEAD`.
- Range notation: `git cherry-pick A..B` cherry-picks all commits from $A$ (exclusive) to $B$ (inclusive). To include $A$, use `A^..B`.

---

## The "Break" Scenario
An active development branch (`feat/experimental-v2`) contains major breaking architectural refactors alongside a critical security vulnerability patch. The engineering team cannot merge the entire experimental branch into `release/1.0.x`, but must surgically extract and apply only the security patch.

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
1. Initialize the sandbox repository and inspect the commits on `feat/experimental-v2`.
2. Locate the specific SHA of the security fix commit: `fix(security): patch critical auth validation vulnerability`.
3. Switch to the `release/1.0.x` maintenance branch.
4. Execute `git cherry-pick -x <security-sha>`.
5. Verify that `auth.py` contains the patched logic, while experimental files (`v2.py`, `theme.py`) were excluded.
6. Test cherry-pick conflict behavior by creating conflicting file modifications and running `git cherry-pick`.
7. Abort the cherry-pick safely using `git cherry-pick --abort`.

---

## Commands Executed
```bash
# 1. Locate the target commit SHA
securitySha=$(git log --grep="fix(security)" --format="%H" feat/experimental-v2)

# 2. Switch to target branch and cherry-pick
git checkout release/1.0.x
git cherry-pick -x $securitySha

# 3. Verify target branch history and files
git log --oneline -n 3
cat auth.py

# 4. Range cherry-pick syntax
git cherry-pick A^..B

# 5. Handling conflicts & aborting
git cherry-pick --abort
```

---

## Expected Result
- The security patch is applied to `release/1.0.x` with a newly generated commit SHA.
- Unrelated files on the experimental branch are not copied over.
- `git cherry-pick --abort` restores the repository to a clean state when conflicts arise.

---

## Actual Observed Output
```text
=== 1. COMMITS ON EXPERIMENTAL BRANCH ===
41136ae feat(v2): add new UI theme engine
b55192e fix(security): patch critical auth validation vulnerability
fe1ddc8 feat(v2): add new v2 architecture
36b517d feat: initial auth baseline v1.0.0

=== 2. LOCATE SECURITY FIX SHA ===
Security Patch Commit SHA: b55192ef8164ff638a943d8d04b96bd8f5475200

=== 3. CHERRY-PICK SECURITY FIX ONTO RELEASE BRANCH ===
release/1.0.x
[release/1.0.x a178751] fix(security): patch critical auth validation vulnerability
 Date: Wed Aug 19 17:53:34 2026 +0530
 1 file changed, 4 insertions(+), 1 deletion(-)

=== 4. VERIFY RELEASE BRANCH LOG & FILE CONTENT ===
a178751 fix(security): patch critical auth validation vulnerability
36b517d feat: initial auth baseline v1.0.0
def validate_token(token):
    # SECURITY PATCH: prevent empty or non-string tokens
    if not isinstance(token, str):
        return False
    return len(token) >= 32

=== 5. CHERRY-PICK ABORT TEST ===
CONFLICT (add/add): Merge conflict in v2.py
error: could not apply fe1ddc8... feat(v2): add new v2 architecture
hint: To abort and get back to the state before "git cherry-pick",
hint: run "git cherry-pick --abort".
On branch test/range-pick
nothing to commit, working tree clean
```

---

## Recovery & Resolution
- If a cherry-pick encounters merge conflicts:
  - Either resolve the conflicts in the affected files, run `git add <file>`, and execute `git cherry-pick --continue`.
  - Or cancel the operation completely using `git cherry-pick --abort`.

---

## What I Learned
- Cherry-picking copies changes as new commits; it does not move or delete original commits from the source branch.
- Always use `git cherry-pick -x` in enterprise repositories to preserve traceability back to the original commit.
- Cherry-picking should be used sparingly (primarily for hotfixes and maintenance backports) because it duplicates commit diffs across branches, which can complicate future merges.

---

## Common Mistakes & Antipatterns
- **Using cherry-pick instead of merging for full features:** Leads to duplicate commits and merge conflicts when branches eventually merge.
- **Forgetting that cherry-pick generates a new SHA:** The cherry-picked commit on the release branch is independent of the original commit.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
