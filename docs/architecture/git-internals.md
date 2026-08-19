# Git Internals: Architecture & The Object Model

Understanding Git at an engineering level requires looking beyond high-level "porcelain" commands (`git add`, `git commit`, `git push`) and understanding Git’s core design: **a content-addressable key-value datastore with a Directed Acyclic Graph (DAG) built on top of it.**

---

## 1. The Content-Addressable Object Model

At its lowest layer, Git is a simple key-value store. The key is a 40-character hexadecimal SHA-1 hash (or 64-character SHA-256 hash in modern repos) derived from the content and a header, and the value is the compressed data itself stored under `.git/objects/`.

```
Content + Header ("blob <size>\0") ───► SHA-1 Hash (Key) ───► .git/objects/ab/c123... (Value)
```

There are four fundamental object types in Git:

| Object Type | Function & Structure |
| :--- | :--- |
| **`blob`** (Binary Large Object) | Stores pure file data without metadata, timestamps, or filenames. |
| **`tree`** (Directory Entry) | Maps filenames, directory modes (e.g. `100644`, `040000`), and hashes to child `blob`s and `tree`s. |
| **`commit`** (History Snapshot) | Points to a root `tree` SHA, zero or more parent commit SHAs, author/committer timestamps, and commit message. |
| **`tag`** (Annotated Tag) | An immutable object pointing to a commit SHA, containing tagger name, timestamp, message, and optional GPG signature. |

---

## 2. Anatomy of the Object Graph (DAG)

When you make a commit in Git, the relationship between these objects forms a Directed Acyclic Graph:

```
[Commit Object: 7f8a9b]
   ├── Root Tree Object: 3d4e5f
   │      ├── blob (100644): c2e4... README.md
   │      └── tree (040000): 9a8b... src/
   │             └── blob (100644): f1e2... main.py
   ├── Parent Commit: 1a2b3c
   ├── Author: Engineer <eng@example.com>
   └── Message: "feat: add initial architecture"
```

Because commits point backward to their parents, history can branch and merge without mutating past nodes.

---

## 3. The Three Trees Model

Git coordinates changes between three conceptual areas:

```
+-------------------+       git add       +-------------------+     git commit     +-------------------+
|   Working Tree    | ──────────────────► |   Staging Index   | ─────────────────► |    Commit Graph   |
| (Files on disk)   | ◄────────────────── | (.git/index)      | ◄───────────────── | (HEAD reference)  |
+-------------------+     git restore     +-------------------+     git reset      +-------------------+
```

1. **Working Tree:** The physical sandbox of files on your local filesystem that you edit directly.
2. **Staging Index (`.git/index`):** A binary file tracking file paths, file modes, and object hashes representing the exact proposed snapshot for the next commit.
3. **Commit History (`HEAD`):** The persistent, immutable graph of commit snapshots committed to the repository.

---

## 4. References & HEAD

Branches and tags in Git are not heavy copies of files; they are simply lightweight pointer files in `.git/refs/`:

- **Branch (`refs/heads/<branch-name>`):** A 41-byte text file containing the SHA of the commit at the tip of the branch. When a new commit is made, Git updates this single pointer.
- **Tag (`refs/tags/<tag-name>`):** An immutable pointer to a specific commit.
- **`HEAD` (`.git/HEAD`):** A symbolic reference (`ref: refs/heads/main`) pointing to the currently checked-out branch pointer.
  - If `HEAD` points directly to a commit SHA instead of a branch ref, Git is in a **Detached HEAD** state.

---

## 5. The Reference Log (Reflog)

The reflog (`.git/logs/`) is Git’s local safety net. Every time `HEAD` or a branch pointer moves—via `commit`, `checkout`, `rebase`, `merge`, or `reset`—Git writes an append-only log entry.

Even if you execute a destructive command like `git reset --hard HEAD~3`, the orphaned commits remain in the object database and can be recovered via their reflog identifier (`HEAD@{1}`). Objects are only deleted after running garbage collection (`git gc`) when their prune grace period expires (default: 30 to 90 days).
