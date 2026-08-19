# EXP-20: Multi-Developer Integration Scenario (Concurrent Branches & Upstream Merges)

**Status:** 🟢 Verified  
**Category:** Remotes & Collaboration  
**Complexity:** Advanced  

---

## Objective
Simulate a realistic multi-engineer collaboration scenario on a central shared Git remote where two developers (`alice` and `bob`) work on concurrent feature branches modifying the same core configuration files and server entrypoints, manage upstream merge conflicts during PR integration, perform clean rebase reconciliation, and merge verified branches into `main`.

---

## Theoretical Background
In enterprise software engineering:
- Multiple engineers branch concurrently from `main`.
- When Alice’s pull request merges to `main` first, the upstream `origin/main` branch moves forward.
- Bob’s feature branch becomes stale and experiences merge conflicts because both developers modified the same code regions in `server.js` and `routes.json`.
- Rather than blindly forcing merges or overriding code, the standard engineering workflow is:
  1. `git fetch origin`: Refresh local tracking cache of remote `main`.
  2. `git rebase origin/main`: Replay local commits on top of the latest upstream `main`.
  3. Inspect 3-way conflict markers (`<<<<<<< HEAD` vs `>>>>>>> <branch>`).
  4. Integrate both changes semantically.
  5. Complete rebase (`git add .` and `git rebase --continue`).
  6. Verify functionality locally before pushing to remote.

---

## Real-World Scenario
A web service team has two active work streams: Alice is building user authentication (`/api/v1/auth/login`), while Bob is adding Prometheus telemetry metrics (`/api/v1/metrics/prometheus`). Both engineers modify `routes.json` and `server.js`. Alice merges PR #1 into `main`. Bob must integrate Alice's merged changes without losing his metrics features.

---

## The "Break" Scenario
When Bob attempts to integrate with upstream `origin/main`, Git detects content merge conflicts in `routes.json` and `server.js`, pausing the rebase operation until Bob manually reconciles the competing changes.

---

## Prerequisites
- Git `>= 2.40`
- PowerShell on Windows or Bash on Linux/macOS

---

## Setup
```powershell
./setup.ps1
cd sandbox/bob-repo
```

---

## Step-by-Step Procedure
1. Initialize the simulated central remote and two developer clones (`alice-repo` and `bob-repo`).
2. In `bob-repo`, fetch upstream changes: `git fetch origin`.
3. Rebase Bob's feature branch on top of `origin/main`: `git rebase origin/main`.
4. Observe Git halting the rebase with merge conflicts in `routes.json` and `server.js`.
5. Inspect the conflict markers using `git status` and file viewers.
6. Resolve the conflicts by combining both Alice's authentication routes and Bob's metrics routes.
7. Stage the resolved files: `git add routes.json server.js`.
8. Continue the rebase: `git rebase --continue`.
9. Verify the rebased linear commit graph: `git log --graph --oneline -n 5`.
10. Push the reconciled branch to the remote and merge into `main` with a standard `--no-ff` PR merge commit.
11. Inspect the final central repository commit topology.

---

## Commands Executed
```bash
# 1. Fetch updated central main
git fetch origin

# 2. Rebase feature branch onto latest origin/main
git rebase origin/main

# 3. Inspect conflict status
git status
cat routes.json
cat server.js

# 4. Resolve conflicts combining both feature sets
# [Edit routes.json and server.js to include both auth and metrics]
git add routes.json server.js
git rebase --continue

# 5. Push reconciled branch & merge PR
git push -u origin feat/bob-metrics
git checkout main
git pull --rebase origin main
git merge --no-ff feat/bob-metrics -m "merge: pull request #2 from bob (feat/bob-metrics)"
git push origin main
git log --graph --oneline -n 7
```

---

## Expected Result
- Git detects 3-way merge conflicts during rebase.
- Conflict markers clearly delineate upstream `main` changes from local branch modifications.
- Rebase continues cleanly once resolved files are staged.
- The final commit graph shows clean merge nodes for both PR #1 (Alice) and PR #2 (Bob).

---

## Actual Observed Output
```text
=== 1. BOB FETCHES UPSTREAM MAIN ===
From C:/Users/mamid/OneDrive/Documents/Anti Gravity/New folder/experiments/06-remotes-and-collaboration/EXP-20-multi-developer-integration/sandbox/central
 * [new branch]      feat/alice-auth -> origin/feat/alice-auth
   8894209..82be619  main            -> origin/main
On branch feat/bob-metrics
nothing to commit, working tree clean

=== 2. BOB INITIATES REBASE ON ORIGIN/MAIN (CONFLICT EXPECTED) ===
Auto-merging routes.json
CONFLICT (content): Merge conflict in routes.json
Auto-merging server.js
CONFLICT (content): Merge conflict in server.js
error: could not apply 4d22e53... feat(metrics): implement Prometheus telemetry endpoint

=== 3. OBSERVE CONFLICT MARKERS IN ROUTES.JSON & SERVER.JS ===
Unmerged paths:
	both modified:   routes.json
	both modified:   server.js

<<<<<<< HEAD
{"routes": ["/api/v1/health", "/api/v1/status", "/api/v1/auth/login"]}
=======
{"routes": ["/api/v1/health", "/api/v1/status", "/api/v1/metrics/prometheus"]}
>>>>>>> 4d22e53 (feat(metrics): implement Prometheus telemetry endpoint)

<<<<<<< HEAD
// Central API Server with Alice Auth
const routes = require('./routes.json');
const authMiddleware = true;
=======
// Central API Server with Bob Metrics
const routes = require('./routes.json');
const telemetryMetrics = true;
>>>>>>> 4d22e53 (feat(metrics): implement Prometheus telemetry endpoint)
console.log('Routes loaded:', routes.routes);

=== 4. RESOLVE CONFLICTS (INTEGRATING BOTH AUTH & METRICS) ===
[detached HEAD 4dd4785] feat(metrics): implement Prometheus telemetry endpoint
 2 files changed, 3 insertions(+), 2 deletions(-)
Successfully rebased and updated refs/heads/feat/bob-metrics.

=== 5. VERIFY REBASED BRANCH GRAPH ===
* 4dd4785 feat(metrics): implement Prometheus telemetry endpoint
*   82be619 merge: pull request #1 from alice (feat/alice-auth)
|\  
| * 7200cec feat(auth): implement user login endpoint and middleware
|/  
* 8894209 feat: initial API baseline

=== 6. PUSH RECONCILED BRANCH & MERGE TO MAIN ===
Merge made by the 'ort' strategy.
 routes.json | 2 +-
 server.js   | 3 ++-
 2 files changed, 3 insertions(+), 2 deletions(-)

=== 7. FINAL CENTRAL REPOSITORY COMMIT TOPOLOGY ===
*   738abc4 merge: pull request #2 from bob (feat/bob-metrics)
|\  
| * 4dd4785 feat(metrics): implement Prometheus telemetry endpoint
|/  
*   82be619 merge: pull request #1 from alice (feat/alice-auth)
|\  
| * 7200cec feat(auth): implement user login endpoint and middleware
|/  
* 8894209 feat: initial API baseline
```

---

## Diagnosis
The conflict occurred because both developers edited the same lines in `routes.json` and `server.js` starting from the common ancestor commit `8894209`. Because Alice merged first, Git could not automatically decide how to reconcile the conflicting additions without manual engineer intervention.

---

## Recovery & Resolution
- Bob resolved the conflict by synthesizing both features: including all 4 route endpoints in `routes.json` and enabling both authentication and telemetry middleware in `server.js`.
- Successfully completed the rebase with `git rebase --continue` and pushed cleanly to remote.

---

## Verification
- Verified `server.js` contains both `authMiddleware` and `telemetryMetrics`.
- Verified `routes.json` contains all four API route paths.
- Verified DAG topology clearly reflects two merged PR branches in sequence.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```

---

## What I Learned
- Rebasing feature branches onto `origin/main` before opening or merging pull requests ensures conflicts are resolved and tested by the feature author rather than burdening repository maintainers.
- Inspecting conflict markers carefully prevents accidental deletion of a colleague’s newly merged code.

---

## Common Mistakes & Antipatterns
- **Choosing `--ours` or `--theirs` blindly during conflict resolution:** Overwrites a teammate's changes entirely without integrating the logic.
- **Merging `main` back into the feature branch repeatedly:** Creates "criss-cross" merge bubbles that clutter history; prefer rebasing feature branches on top of `origin/main`.
