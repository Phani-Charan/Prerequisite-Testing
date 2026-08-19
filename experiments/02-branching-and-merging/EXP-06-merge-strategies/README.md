# EXP-06: Merge Strategies (Fast-Forward vs --no-ff vs Squash Merge)

**Status:** 🟢 Verified  
**Category:** Branching & Merging  
**Complexity:** Intermediate  

---

## Objective
Demonstrate and compare the architectural and topological DAG differences produced by Git's primary merge strategies: Fast-Forward merge, Non-Fast-Forward merge (`--no-ff`), and Squash merge (`--squash`).

---

## Theoretical Background
When integrating a feature branch into a target branch, Git supports multiple integration strategies:

1. **Fast-Forward Merge (`git merge <branch>`)**:
   - Condition: Target branch has no new commits since the feature branch diverged.
   - Behavior: Moves the branch pointer forward to the tip of the incoming branch.
   - Topology: Strictly linear. No merge commit object is created.

2. **Non-Fast-Forward Merge (`git merge --no-ff <branch>`)**:
   - Behavior: Always creates an explicit merge commit object with two parents (`Parent 1: HEAD`, `Parent 2: incoming branch`).
   - Topology: Preserves historical branch encapsulation and integration boundaries.

3. **Squash Merge (`git merge --squash <branch>`)**:
   - Behavior: Takes all file modifications from the feature branch, stages them into the index on `HEAD`, and leaves `HEAD` uncommitted.
   - Topology: Results in a single 1-parent commit. The branch history is completely flattened and disconnected from the feature branch commits.

---

## The "Break" Scenario
An engineering team needs to choose appropriate merge workflows for different branch types (hotfixes, enterprise features, short-lived PRs). We construct 3 concurrent feature branches on the same baseline to directly observe their resulting graph topologies and commit relationships.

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
1. Initialize the sandbox repository with three independent feature branches (`feat/feature-a`, `feat/feature-b`, `feat/feature-c`).
2. Integrate `feat/feature-a` using standard Fast-Forward: `git merge feat/feature-a`.
3. Inspect `git log --graph` to verify the linear pointer movement.
4. Integrate `feat/feature-b` using explicit Non-Fast-Forward: `git merge --no-ff feat/feature-b`.
5. Inspect `git log --graph` to verify the creation of a 2-parent merge commit preserving branch lines.
6. Integrate `feat/feature-c` using Squash merge: `git merge --squash feat/feature-c` followed by `git commit`.
7. Inspect `git log --graph --all` to observe how each strategy formatted the final repository DAG.

---

## Commands Executed
```bash
# 1. Fast-Forward merge
git merge feat/feature-a
git log --graph --oneline -n 4

# 2. Non-Fast-Forward merge
git merge --no-ff -m "merge: integrate feature-b with explicit merge commit" feat/feature-b
git log --graph --oneline -n 6

# 3. Squash merge
git merge --squash feat/feature-c
git commit -m "feat(c): integrate metrics module via squash merge"

# 4. View entire composite DAG
git log --graph --oneline --all
```

---

## Expected Result
- Fast-Forward produces no new commit SHA (advances pointer).
- `--no-ff` produces an explicit 2-parent merge node (`*   <sha>`).
- `--squash` produces a regular 1-parent commit containing all combined changes while leaving the original branch commits unlinked.

---

## Actual Observed Output
```text
=== 1. FAST-FORWARD MERGE (Feature A) ===
Updating 5614108..7704359
Fast-forward
 system.js | 2 ++
 1 file changed, 2 insertions(+)
* 7704359 feat(a): complete feature a
* f14d033 feat(a): implement feature a step 1
* 5614108 feat: initial core system baseline

=== 2. NON-FAST-FORWARD MERGE --no-ff (Feature B) ===
Merge made by the 'ort' strategy.
 auth.js | 1 +
 1 file changed, 1 insertion(+)
 create mode 100644 auth.js
*   cdab87a merge: integrate feature-b with explicit merge commit
|\  
| * 63414ee feat(b): add session handler
| * 48e0e22 feat(b): add auth module
* | 7704359 feat(a): complete feature a
* | f14d033 feat(a): implement feature a step 1
|/  
* 5614108 feat: initial core system baseline

=== 3. SQUASH MERGE (Feature C) ===
Squash commit -- not updating HEAD
Automatic merge went well; stopped before committing as requested
[main 4361e01] feat(c): integrate metrics module via squash merge
 1 file changed, 1 insertion(+)
 create mode 100644 metrics.js
* 4361e01 feat(c): integrate metrics module via squash merge
*   cdab87a merge: integrate feature-b with explicit merge commit
|\  
| * 63414ee feat(b): add session handler
| * 48e0e22 feat(b): add auth module
* | 7704359 feat(a): complete feature a
* | f14d033 feat(a): implement feature a step 1
|/  
* 5614108 feat: initial core system baseline

=== 4. FINAL DAG GRAPH TOPOLOGY ===
* 4361e01 feat(c): integrate metrics module via squash merge
*   cdab87a merge: integrate feature-b with explicit merge commit
|\  
| * 63414ee feat(b): add session handler
| * 48e0e22 feat(b): add auth module
* | 7704359 feat(a): complete feature a
* | f14d033 feat(a): implement feature a step 1
|/  
| * 28cc655 feat(c): complete metrics collection
| * 391f0fb feat(c): add metrics scaffold
|/  
* 5614108 feat: initial core system baseline
```

---

## Recovery & Resolution
- **Undoing a Fast-Forward Merge:** Reset the pointer back to the pre-merge commit: `git reset --hard 5614108`.
- **Undoing a Non-Fast-Forward Merge:** `git reset --hard HEAD~1` (locally) or `git revert -m 1 <merge-sha>` (publicly).
- **Undoing a Squash Merge:** `git reset --hard HEAD~1`.

---

## What I Learned
- Squash merges do not establish a merge relationship in the DAG; Git will not recognize `feat/feature-c` as merged if you inspect `git branch --merged`.
- Non-fast-forward merges (`--no-ff`) are essential for release and long-running feature branch architectures (e.g. GitFlow) to keep track of when code landed together.
- Fast-forward merges keep history linear and simplified in Trunk-Based Development workflows.

---

## Common Mistakes & Antipatterns
- **Continuing to commit on a branch after a Squash merge:** Because Git has no parent pointer linking the squash commit to the branch, subsequent merges of that branch will encounter redundant or duplicate conflict errors.
- **Using `--no-ff` on tiny typo fixes:** Creates unnecessary merge bubble noise on commit graphs.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
