# EXP-19: Broken Release Recovery (Tag Mispointing & Hotfix Management)

**Status:** 🟢 Verified  
**Category:** Releases & Tagging  
**Complexity:** Intermediate  

---

## Objective
Simulate a production release incident where an annotated release tag (`v2.1.0`) is published pointing to a defective commit, and execute the standard Git release engineering remediation protocol: branching a dedicated maintenance stream, applying a hotfix, cutting an emergency patch tag (`v2.1.1`), and merging the hotfix back into `main` to prevent regression.

---

## Theoretical Background
In production version control:
- **Tags are Immutable Contracts:** Once an annotated tag (such as `v2.1.0`) is pushed to a remote server or consumed by package managers (npm, PyPI, Docker), force-moving or deleting the tag (`git tag -f`) breaks client cache checksums and automated build pipelines.
- **Semantic Versioning Recovery Protocol:**
  1. Do NOT delete published production tags if external systems may have consumed them.
  2. Branch a dedicated release maintenance line from the flawed tag: `git checkout -b release/2.1.x v2.1.0`.
  3. Author an isolated hotfix commit on the release branch.
  4. Cut a new patch release tag: `git tag -a v2.1.1 -m "Release v2.1.1: Urgent hotfix..."`.
  5. Backport / merge the release maintenance branch into `main` (`git merge --no-ff release/2.1.x`) to ensure the bugfix is preserved in future releases.

---

## Real-World Scenario
A release manager tagged `v2.1.0` during a deployment window. Shortly after release, production monitors reported connection timeouts because `dbTimeoutMs` was accidentally set to `0` in `db.config.json`. Docker containers and Kubernetes clusters are already pulling `v2.1.0`. The engineering team must issue an immediate patch `v2.1.1`.

---

## The "Break" Scenario
The tag `v2.1.0` points to commit `b384c98`, which introduces a breaking zero-millisecond connection timeout. `main` has already moved forward with subsequent unrelated UI commits.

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
1. Initialize the sandbox repository and inspect the defective release tag: `git tag -n` and `git show v2.1.0`.
2. Create and checkout a maintenance branch rooted at the defective tag: `git checkout -b release/2.1.x v2.1.0`.
3. Apply the hotfix in `db.config.json` (restoring timeout to `5000ms`) and commit.
4. Cut the official patch tag `v2.1.1`: `git tag -a v2.1.1 -m "Release v2.1.1: Fix critical database connection timeout in v2.1.0"`.
5. Switch to `main` and integrate the hotfix with `git merge --no-ff release/2.1.x`.
6. Inspect the commit graph: `git log --graph --oneline -n 5`.
7. Verify all tags are listed cleanly.

---

## Commands Executed
```bash
# 1. Audit defective release tag
git tag -n
git show v2.1.0 --stat

# 2. Branch release maintenance stream from tag
git checkout -b release/2.1.x v2.1.0

# 3. Apply hotfix on release maintenance stream
# [Set dbTimeoutMs: 5000 in db.config.json]
git commit -am "fix(db): restore valid database timeout to 5000ms"

# 4. Cut emergency patch tag
git tag -a v2.1.1 -m "Release v2.1.1: Fix critical database connection timeout in v2.1.0"

# 5. Integrate hotfix back into main
git checkout main
git merge --no-ff release/2.1.x -m "merge: integrate release/2.1.x hotfix into main"
git log --graph --oneline -n 5
```

---

## Expected Result
- `release/2.1.x` isolates the hotfix without pulling in in-flight development commits from `main`.
- `v2.1.1` provides a clean, forward-versioned release artifact for deployment.
- Merging `release/2.1.x` into `main` preserves the hotfix for future releases.

---

## Actual Observed Output
```text
=== 1. AUDIT DEFECTIVE RELEASE TAG (v2.1.0) ===
v2.0.0          Release v2.0.0: Stable release
v2.1.0          Release v2.1.0: Defective release with 0ms connection timeout
tag v2.1.0
Tagger: Release Manager <release@lab.local>
Date:   Wed Aug 19 18:19:38 2026 +0530

Release v2.1.0: Defective release with 0ms connection timeout

commit b384c984c9d2654ada310df9d3b17763217bb1e9
Author: Release Manager <release@lab.local>
Date:   Wed Aug 19 18:19:38 2026 +0530

    feat(db): optimize connection pooling

 db.config.json | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)
{"version": "2.1.0", "dbTimeoutMs": 0}

=== 2. CUT RELEASE MAINTENANCE BRANCH FROM FLAWED TAG ===
Switched to a new branch 'release/2.1.x'
On branch release/2.1.x
nothing to commit, working tree clean

=== 3. APPLY PRODUCTION HOTFIX ON MAINTENANCE STREAM ===
[release/2.1.x f284661] fix(db): restore valid database timeout to 5000ms
 1 file changed, 1 insertion(+), 1 deletion(-)
f284661 fix(db): restore valid database timeout to 5000ms
b384c98 feat(db): optimize connection pooling

=== 4. CUT NEW PATCH RELEASE TAG (v2.1.1) ===
v2.0.0          Release v2.0.0: Stable release
v2.1.0          Release v2.1.0: Defective release with 0ms connection timeout
v2.1.1          Release v2.1.1: Fix critical database connection timeout in v2.1.0

=== 5. MERGE HOTFIX STREAM BACK INTO MAIN ===
Switched to branch 'main'
Merge made by the 'ort' strategy.
 db.config.json | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)
*   f596583 merge: integrate release/2.1.x hotfix into main
|\  
| * f284661 fix(db): restore valid database timeout to 5000ms
* | c06fb05 feat(ui): add dashboard component
|/  
* b384c98 feat(db): optimize connection pooling
* 5e63298 feat(telemetry): add latency metrics
```

---

## Diagnosis
The defect occurred when a premature experimental refactor was included in the release candidate before QA sign-off. Because `v2.1.0` was already published, force-recreating the tag would break package managers; the correct architectural response was cutting `release/2.1.x` and issuing `v2.1.1`.

---

## Recovery & Resolution
- Isolated the release codebase via `git checkout -b release/2.1.x v2.1.0`.
- Applied and committed the targeted configuration fix.
- Tagged `v2.1.1` as the official emergency release.
- Merged the patch back to `main` via `--no-ff` merge node `f596583`.

---

## Verification
- Verified `git tag -n` lists `v2.0.0`, `v2.1.0`, and `v2.1.1`.
- Verified `db.config.json` contains valid `5000ms` timeout on both `release/2.1.x` and `main`.
- Verified DAG topology clearly documents the merge back to mainline.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```

---

## What I Learned
- Production release tags should be treated as immutable; creating semantic patch versions (`v2.1.1`) maintains build reliability.
- Maintaining dedicated release branches (`release/2.1.x`) enables teams to ship emergency fixes without including unstable features in development on `main`.

---

## Common Mistakes & Antipatterns
- **Force moving or deleting published release tags (`git tag -f`):** Corrupts remote build caches and causes checksum verification errors across CI/CD environments.
- **Fixing the bug on `main` and tagging without isolating the release:** Bundles incomplete, untested development commits into the emergency patch.
