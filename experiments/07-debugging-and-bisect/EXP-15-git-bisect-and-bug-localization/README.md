# EXP-15: Git bisect & Automated Bug Localization

**Status:** 🟢 Verified  
**Category:** Debugging & Forensics  
**Complexity:** Advanced  

---

## Objective
Demonstrate how to isolate and identify the exact commit that introduced a regression in a codebase using `git bisect` binary search over the commit graph in $O(\log N)$ time, and automate the debugging loop using `git bisect run` with an automated test script.

---

## Theoretical Background
When a regression or silent bug is discovered in a production repository with hundreds or thousands of commits, manual inspection is infeasible:
- **`git bisect`**: Uses binary search to divide the commit range in half at each step.
  - Number of steps required for $N$ commits is approximately $\log_2(N)$. For 1,000 commits, `git bisect` isolates the offending commit in only $pprox 10$ steps.
- **Bisect Lifecycle**:
  1. `git bisect start`: Initiates the bisect session.
  2. `git bisect bad <sha>`: Declares a commit containing the broken behavior (defaults to `HEAD`).
  3. `git bisect good <sha>`: Declares an older baseline commit known to be working.
  4. `git bisect run <script>`: Automatically checks out midpoints, executes the test script, interprets exit codes (Exit 0 = good, Exit 1-127 except 125 = bad), and pinpoints the first bad commit.
  5. `git bisect reset`: Cleans up bisect state and returns `HEAD` to your original branch.

---

## The "Break" Scenario
A mathematical calculation engine in `calculator.py` is failing test assertions on `HEAD`. The repository contains 8 sequential commits including refactorings, config updates, and documentation. We must isolate the exact breaking commit automatically without manual code inspection.

---

## Prerequisites
- Git `>= 2.40`
- Python 3.x (used for the automated test script)
- PowerShell on Windows or Bash on Linux/macOS

---

## Setup
```powershell
./setup.ps1
cd sandbox
```

---

## Step-by-Step Procedure
1. Initialize the sandbox repository and inspect the 8 sequential commits.
2. Run the automated test script `python test_calc.py` on `HEAD` and observe the failure.
3. Start the bisect wizard: `git bisect start`.
4. Mark the current failing `HEAD` as bad: `git bisect bad HEAD`.
5. Mark the initial baseline commit as good: `git bisect good <commit-1-sha>`.
6. Launch automated binary search: `git bisect run python test_calc.py`.
7. Observe Git automatically checking out midpoint commits, running the test, and identifying the first bad commit.
8. Review the pinpointed commit diff and author details.
9. Conclude the bisect session: `git bisect reset`.

---

## Commands Executed
```bash
# 1. Verify test failure on HEAD
python test_calc.py

# 2. Start bisect session
git bisect start
git bisect bad HEAD

# 3. Mark known good baseline commit
goodSha=$(git log --grep="feat: initial calculator baseline" --format="%H")
git bisect good $goodSha

# 4. Automate binary search with test runner
git bisect run python test_calc.py

# 5. Reset bisect session
git bisect reset
```

---

## Expected Result
- Git calculates the number of revisions to test ($pprox 2$ steps for 8 commits).
- `git bisect run` automatically executes tests at each midpoint.
- Git halts at the exact commit introducing the corrupted math logic (`refactor(math): optimize performance of addition engine`).

---

## Actual Observed Output
```text
=== 1. FULL COMMIT LOG (8 commits) ===
ebcc683 chore: finalize production configuration
1e25062 feat: add CLI entrypoint
3f50285 docs: add documentation notes
600c81c feat: add logger module
0c6a041 refactor(math): optimize performance of addition engine
69c2bc4 feat: add config file
3f39107 feat: add input sanitization
165553e feat: initial calculator baseline (v1.0)

=== 2. RUNNING AUTOMATED TEST ON HEAD (Fails) ===
[FAIL] calculate(10, 5) returned 0, expected 15

=== 3. STARTING GIT BISECT ===
status: waiting for both good and bad commits
status: waiting for good commit(s), bad commit known
Marking good baseline commit: 165553ed58b6b0f6b7183feda4fd585e5d5cae5e
Bisecting: 3 revisions left to test after this (roughly 2 steps)
[0c6a0413bfe451011fdb8da15da05c5ba774ed84] refactor(math): optimize performance of addition engine

=== 4. RUNNING AUTOMATED BINARY SEARCH (git bisect run) ===
running 'python' 'test_calc.py'
[FAIL] calculate(10, 5) returned 0, expected 15
Bisecting: 0 revisions left to test after this (roughly 1 step)
[69c2bc4e585a8165b520211ca387da365fe0133d] feat: add config file
running 'python' 'test_calc.py'
[PASS] calculate(10, 5) == 15
0c6a0413bfe451011fdb8da15da05c5ba774ed84 is the first bad commit
commit 0c6a0413bfe451011fdb8da15da05c5ba774ed84
Author: QA Engineer <qa@lab.local>
Date:   Wed Aug 19 18:04:17 2026 +0530

    refactor(math): optimize performance of addition engine

 calculator.py | 4 ++--
 1 file changed, 2 insertions(+), 2 deletions(-)
bisect found first bad commit

=== 5. RESETTING BISECT & INSPECTING ROOT CAUSE COMMIT ===
Previous HEAD position was 69c2bc4 feat: add config file
Switched to branch 'main'
```

---

## Recovery & Resolution
- Once `git bisect` identifies the breaking commit SHA:
  - If the commit is isolated, revert it directly: `git revert <bad-commit-sha>`.
  - Or author a surgical bugfix commit on top of `HEAD`.
- Always conclude bisect sessions with `git bisect reset` to return your working tree to its original branch tip.

---

## What I Learned
- `git bisect run` reduces hours of manual regression hunting into seconds by automating binary search.
- The test script must return exit code `0` for success and non-zero (1–127 except 125) for failure. Exit code `125` tells Git to skip an untestable commit (e.g. broken build dependency).
- Maintaining atomic commits with clear descriptions makes `git bisect` exponentially more effective because the pinpointed commit contains only the relevant defect.

---

## Common Mistakes & Antipatterns
- **Forgetting `git bisect reset`:** Leaves `HEAD` in a detached state at an intermediate historical commit.
- **Using a test script that produces non-deterministic exit codes:** Flaky tests corrupt the binary search direction.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
