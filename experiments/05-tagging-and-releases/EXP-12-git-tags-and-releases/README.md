# EXP-12: Git Tags & Release History (Lightweight vs Annotated Tags)

**Status:** 🟢 Verified  
**Category:** Releases & Tagging  
**Complexity:** Intermediate  

---

## Objective
Demonstrate Git's release tagging architecture by creating and inspecting **Lightweight Tags** vs. **Annotated Tags** in the object database, managing semantic versioning tags (`v1.0.0`), and automatically generating build identifiers using `git describe`.

---

## Theoretical Background
Git supports two distinct types of tags:

1. **Lightweight Tags (`git tag <name>`)**:
   - Simply a reference pointer file in `.git/refs/tags/<name>` containing a 40-character commit SHA.
   - Contains no metadata, no author, no date, and no message.
   - Ideal for temporary local bookmarks or private test snapshots.

2. **Annotated Tags (`git tag -a <name> -m "<msg>"`)**:
   - A full, immutable Git object stored in `.git/objects/` of type `tag`.
   - Contains the tagger name, email, timestamp, release message, and a pointer to the target commit object.
   - Can be cryptographically signed with GPG (`git tag -s`).
   - The standard requirement for production software releases and GitHub Releases.

3. **`git describe`**:
   - Inspects the commit graph to find the most recent annotated tag reachable from the current commit.
   - Formats a deterministic build identifier: `<tag>-<commits-ahead>-g<short-sha>` (e.g. `v1.0.0-3-ge71b5d9`).

---

## The "Break" Scenario
A release engineering team needs to publish a production version `v1.0.0` with release notes and author verification, while simultaneously distinguishing it from internal build snapshots and using `git describe` for automated CI build version stamping.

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
1. Initialize the sandbox repository and inspect the baseline commit.
2. Create an annotated tag `v1.0.0` with a release message: `git tag -a v1.0.0 -m "Release v1.0.0..."`.
3. Make additional feature and bugfix commits on `main`.
4. Create a lightweight tag for a temporary build snapshot: `git tag v1.1.0-lightweight`.
5. Make another commit to advance `main` past the tag.
6. Inspect the tag list: `git tag -n`.
7. Inspect the underlying object types of both tags using `git cat-file -t`.
8. Inspect tag content using `git cat-file -p` and `git show`.
9. Generate dynamic build identifiers using `git describe --tags`.

---

## Commands Executed
```bash
# 1. Create annotated tag
git tag -a v1.0.0 -m "Release v1.0.0: Initial production release with core API"

# 2. Create lightweight tag
git tag v1.1.0-lightweight

# 3. List tags with annotations
git tag -n

# 4. Inspect annotated tag object
annotatedSha=$(git rev-parse v1.0.0)
git cat-file -t $annotatedSha
git cat-file -p $annotatedSha

# 5. Inspect lightweight tag reference
lightweightSha=$(git rev-parse v1.1.0-lightweight)
git cat-file -t $lightweightSha
git cat-file -p $lightweightSha

# 6. Generate build string with git describe
git describe --tags --long
```

---

## Expected Result
- Annotated tag references an explicit object of type `tag` containing author metadata and release message.
- Lightweight tag points directly to an object of type `commit`.
- `git describe` returns `<tag>-<count>-g<sha>` indicating commits ahead of the latest tag.

---

## Actual Observed Output
```text
=== 1. LISTING TAGS ===
v1.0.0          Release v1.0.0: Initial production release with core API
v1.1.0-lightweight fix(mem): resolve memory leak in background worker

=== 2. ANNOTATED TAG OBJECT INSPECTION (v1.0.0) ===
Annotated Tag Object SHA: 9220412026decf5e11b25b04428770dcdee61561
tag
object 80c98d810fe2c6f233343d5a618174b453fdce9b
type commit
tag v1.0.0
tagger Release Engineer <release@lab.local> 1787142755 +0530

Release v1.0.0: Initial production release with core API

=== 3. LIGHTWEIGHT TAG INSPECTION (v1.1.0-lightweight) ===
Lightweight Tag Reference SHA: 9d2cd9e54d079a9c6021d58eb465fb3178f70b2a
commit
tree 903145e0f8ac8a84f6336d118a7e1e846dc3ad7c
parent 1ee80120a3915e21afee3c34e0acd5c0857df67c
author Release Engineer <release@lab.local> 1787142755 +0530
committer Release Engineer <release@lab.local> 1787142755 +0530

fix(mem): resolve memory leak in background worker

=== 4. GIT SHOW COMPARISON ===
--- git show v1.0.0 (Annotated) ---
tag v1.0.0
Tagger: Release Engineer <release@lab.local>
Date:   Wed Aug 19 18:02:35 2026 +0530

Release v1.0.0: Initial production release with core API

commit 80c98d810fe2c6f233343d5a618174b453fdce9b
Author: Release Engineer <release@lab.local>
Date:   Wed Aug 19 18:02:35 2026 +0530

    feat: release version 1.0.0 baseline

--- git show v1.1.0-lightweight (Lightweight) ---
commit 9d2cd9e54d079a9c6021d58eb465fb3178f70b2a
Author: Release Engineer <release@lab.local>
Date:   Wed Aug 19 18:02:35 2026 +0530

    fix(mem): resolve memory leak in background worker

=== 5. GENERATING BUILD VERSION WITH GIT DESCRIBE ===
v1.1.0-lightweight-1-ge71b5d9
```

---

## Recovery & Resolution
- **Deleting a local tag:** `git tag -d <tag-name>`.
- **Deleting a remote tag:** `git push origin --delete <tag-name>` (or `git push origin :refs/tags/<tag-name>`).
- **Pushing tags explicitly:** Git does not push tags automatically during `git push`. To push annotated tags, run `git push origin <tag-name>` or `git push origin --tags`.

---

## What I Learned
- Lightweight tags are just pointers, whereas annotated tags create permanent tag objects with audit history.
- `git describe` is the standard tool for embedding dynamic, human-readable semantic versions into build binaries and Docker images during CI/CD execution.
- Annotated tags should always be used for public releases to preserve the author identity and release notes.

---

## Common Mistakes & Antipatterns
- **Assuming `git push` pushes tags by default:** `git push` only pushes branches unless `--tags` or explicit tag names are specified.
- **Using lightweight tags for production releases:** Lightweight tags lack author metadata, timestamps, and signature support.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
