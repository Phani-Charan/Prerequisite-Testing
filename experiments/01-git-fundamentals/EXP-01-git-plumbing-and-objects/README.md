# EXP-01: Git Plumbing & Object Database Internals

**Status:** 🟢 Verified  
**Category:** Fundamentals  
**Complexity:** Intermediate  

---

## Objective
Deconstruct Git's porcelain layer (`git add`, `git commit`) by manually constructing a valid Git commit entirely using low-level plumbing commands (`hash-object`, `cat-file`, `update-index`, `write-tree`, `commit-tree`, `update-ref`).

---

## Theoretical Background
Git is fundamentally a content-addressable key-value datastore. High-level commands (porcelain) are wrappers around lower-level primitives (plumbing):
- **`blob`**: Stores raw unformatted file contents keyed by SHA-1 hash.
- **`tree`**: Represents a directory structure, mapping filenames, permissions (`100644`, `040000`), and hashes to child blobs and trees.
- **`commit`**: Points to a root `tree` SHA, author/committer metadata, and parent commit SHAs.
- **`refs`**: Text files in `.git/refs/heads/` storing the 40-character SHA of the latest branch commit.

---

## The "Break" Scenario
Instead of using standard high-level porcelain commands (`git add` and `git commit`), we isolate Git's internal object store and build history from the ground up without relying on automated staging abstractions.

---

## Prerequisites
- Git `>= 2.40`
- PowerShell on Windows or Bash on Linux/macOS

---

## Setup
Run the automated sandbox setup script:
```powershell
./setup.ps1
cd sandbox
```

---

## Step-by-Step Procedure
1. Create a raw blob from `hello.txt` using `git hash-object -w`.
2. Inspect the created object type and content using `git cat-file`.
3. Add the blob directly into Git's staging index via `git update-index --add --cacheinfo`.
4. Write the staging tree into a tree object using `git write-tree`.
5. Create a commit object pointing to the root tree using `git commit-tree`.
6. Update the branch reference (`refs/heads/main`) using `git update-ref`.
7. Verify the resulting commit graph using `git log`.

---

## Commands Executed
```bash
# 1. Write file content into Git's object store as a blob
blobSha=$(git hash-object -w hello.txt)

# 2. Inspect the blob object
git cat-file -t $blobSha
git cat-file -p $blobSha

# 3. Stage the blob into the index with file mode 100644
git update-index --add --cacheinfo 100644 $blobSha hello.txt

# 4. Write the index to a tree object
treeSha=$(git write-tree)
git cat-file -p $treeSha

# 5. Create a commit object referencing the tree
commitSha=$(echo "feat: initial commit via plumbing" | git commit-tree $treeSha)
git cat-file -p $commitSha

# 6. Point main branch to the newly created commit
git update-ref refs/heads/main $commitSha

# 7. Verify commit in log
git log -n 1 --stat
```

---

## Expected Result
- A blob object is created in `.git/objects/`.
- A tree object maps `100644 blob <sha> hello.txt`.
- A commit object references the tree and contains author/committer timestamps.
- `git log` displays a valid, fully formed initial commit.

---

## Actual Observed Output
```text
Blob SHA: 79409d9e6834c71e0dd5f9e8bb38d2f902a8fe8a
blob
Hello, Git Plumbing!
Tree SHA: b3247c105d61d9b1d6369e984fd2cb015799cd21
100644 blob 79409d9e6834c71e0dd5f9e8bb38d2f902a8fe8a    hello.txt
Commit SHA: 2b6ce2f06f05164738e928e1a49f0aa155b8959b
tree b3247c105d61d9b1d6369e984fd2cb015799cd21
author Lab Engineer <engineer@lab.local> 1787139900 +0530
committer Lab Engineer <engineer@lab.local> 1787139900 +0530

feat: initial commit via plumbing

commit 2b6ce2f06f05164738e928e1a49f0aa155b8959b
Author: Lab Engineer <engineer@lab.local>
Date:   Wed Aug 19 17:15:00 2026 +0530

    feat: initial commit via plumbing

 hello.txt | 1 +
 1 file changed, 1 insertion(+)
```

---

## Recovery & Resolution
Because we used plumbing commands, `HEAD` initially pointed to `refs/heads/main` while `refs/heads/main` did not exist. Running `git update-ref refs/heads/main $commitSha` resolved the dangling reference and attached the commit cleanly to the active branch.

---

## What I Learned
- Git does not store diffs between files; it stores complete snapshots (trees pointing to blobs).
- Filenames and directory paths are stored only inside `tree` objects, never inside `blob` objects.
- A commit is simply a text document referencing a root tree SHA, parent commit SHAs, committer info, and a message.

---

## Common Mistakes & Antipatterns
- **Omitting `-w` on `git hash-object`:** Computes the SHA hash without actually writing the compressed object to disk in `.git/objects/`.
- **Invalid file mode in `update-index`:** Git supports specific modes only (`100644` for standard files, `100755` for executables, `120000` for symlinks).

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```
