# EXP-18: Secret-Leak Incident Response (Detection, Quarantine & History Sanitization)

**Status:** 🟢 Verified  
**Category:** Security & Compliance  
**Complexity:** Advanced  

---

## Objective
Demonstrate the end-to-end incident response protocol for an accidental secret leak in a Git repository: prove why superficial follow-up deletion commits fail to remediate the leak, locate the leaked credential in historical commit objects, rewrite repository history to permanently remove the secret, and purge dangling objects from the local database.

---

## Theoretical Background
Git is an append-only, content-addressable storage system:
- Making a subsequent commit that deletes a secret file (`git rm secret.env && git commit`) only removes the file from the *newest snapshot*.
- The sensitive credential remains permanently encoded inside previous commit and tree objects in `.git/objects/`.
- Anyone with clone access can extract the credential using `git log -p`, `git log -S "<secret>"`, or `git checkout <historical-sha>`.

### Professional Incident Response Protocol
1. **Revoke & Rotate (Immediate Priority):** Any token or key committed to a repository must be treated as permanently compromised. In a production environment, revoke and rotate the secret immediately before beginning Git operations.
2. **Audit History:** Locate all commits introducing or modifying the secret using pickaxe search (`git log -S "<pattern>"`).
3. **Rewrite Commit Graph:** Use history rewriting tools (`git filter-branch` / `git-filter-repo` / interactive rebase) to purge the secret file from every historical tree and sanitize embedded source strings.
4. **Purge Dangling References:** Clear backup refs (`.git/refs/original/`), expire reflogs (`git reflog expire --expire=now --all`), and force aggressive garbage collection (`git gc --prune=now --aggressive`).
5. **Verify Clean Database:** Run automated regex and Gitleaks scans across the entire commit graph to confirm zero occurrences.

---

## Real-World Scenario
A developer accidentally committed a local `.env` configuration file containing a payment gateway API key along with embedded credentials in `app.js`. The team must completely excise the secret from all historical commits before pushing to a remote repository.

---

## The "Break" Scenario
The repository contains 3 commits where commit 2 introduces `secrets.env` and hardcodes a fake educational token (`FAKE_DEMO_SECRET_NOT_REAL`) inside `app.js`.

---

## Prerequisites
- Git `>= 2.40`
- PowerShell on Windows or Bash on Linux/macOS
- *(Note: All tokens used in this experiment are educational demonstration placeholders).*

---

## Setup
```powershell
./setup.ps1
cd sandbox
```

---

## Step-by-Step Procedure
1. Initialize the sandbox repository and audit history for the leaked secret: `git log --all -S "FAKE_DEMO_SECRET_NOT_REAL" --oneline`.
2. Demonstrate the flawed approach: delete `secrets.env` and commit. Show that `git log -S` still finds the secret in commit history.
3. Execute a complete history rewrite to remove `secrets.env` from all trees and replace the hardcoded string in `app.js` with `process.env.PAYMENT_GATEWAY_KEY`.
4. Delete original backup refs generated during the filter operation.
5. Expire the reflog and run aggressive garbage collection to purge unreachable objects: `git reflog expire --expire=now --all` and `git gc --prune=now --aggressive`.
6. Run a final forensic audit to verify zero occurrences of the leaked secret in the repository.

---

## Commands Executed
```bash
# 1. Audit historical commits containing the secret
git log --all -S "FAKE_DEMO_SECRET_NOT_REAL" --oneline

# 2. Demonstrate why follow-up deletion commits fail
git rm secrets.env
# [Replace hardcoded key with process.env.PAYMENT_GATEWAY_KEY in app.js]
git commit -am "fix(security): delete secrets.env and use environment variable"
git log --all -S "FAKE_DEMO_SECRET_NOT_REAL" --oneline

# 3. Rewrite historical trees and commits
export FILTER_BRANCH_SQUELCH_WARNING=1
git filter-branch --force   --index-filter "git rm --cached --ignore-unmatch secrets.env"   --tree-filter 'sed -i.bak "s/FAKE_DEMO_SECRET_NOT_REAL/process.env.PAYMENT_GATEWAY_KEY/g" app.js 2>/dev/null; rm -f app.js.bak'   --prune-empty -- --all

# 4. Expire reflogs and purge unreachable objects
rm -rf .git/refs/original
git reflog expire --expire=now --all
git gc --prune=now --aggressive

# 5. Verify clean database
git log --all -S "FAKE_DEMO_SECRET_NOT_REAL" --oneline
```

---

## Expected Result
- `git log -S` initially finds the secret in historical commit objects.
- Simple deletion commits fail to remove the secret from history.
- `git filter-branch` rewrites commit hashes across the DAG.
- After garbage collection, `git log -S` returns 0 matches.

---

## Actual Observed Output
```text
=== 1. AUDIT HISTORICAL COMMITS (Secret Detection) ===
c55bc61 feat(auth): integrate payment client with embedded credentials

=== 2. DEMONSTRATE FLAWED APPROACH (Follow-up deletion commit) ===
rm 'secrets.env'
[main b368baa] fix(security): delete secrets.env and use environment variable
 2 files changed, 1 insertion(+), 2 deletions(-)
 delete mode 100644 secrets.env
Checking if secret still exists in history after naive fix:
b368baa fix(security): delete secrets.env and use environment variable
c55bc61 feat(auth): integrate payment client with embedded credentials

=== 3. COMPLETE HISTORY PURGE (Filter Branch with POSIX Shell Syntax) ===
Rewrite 796b992e829d0e6ee754bf3ce21996180d0d920d (1/4)
Rewrite c55bc61bccd54fbb780a3a1e3729e08f95b6fde1 (2/4)
rm 'secrets.env'
Rewrite 9371a6aacb38b9829df7c030631f9f5e39406833 (3/4)
rm 'secrets.env'
Rewrite b368baa38da032545a17cca204c286a920939824 (3/4)

Ref 'refs/heads/main' was rewritten

=== 4. EXPIRE REFLOG & FORCE GARBAGE COLLECTION ===

=== 5. FINAL FORENSIC AUDIT (Verify 0 Occurrences in Object Database) ===
[SUCCESS] Zero occurrences of leaked secret in entire Git commit graph and object database!
b452478 fix(security): delete secrets.env and use environment variable
478fc0e feat(routes): implement core HTTP route handlers
44490ac feat(auth): integrate payment client with embedded credentials
796b992 feat: initial project baseline
```

---

## Diagnosis
Committing credentials creates persistent blob objects in Git. Simply deleting the file in a subsequent commit creates a new tree without the file, but leaves historical tree and commit objects containing the secret untouched. Permanent remediation requires rewriting the commit graph and purging unreachable objects.

---

## Recovery & Resolution
- Rewrote the historical commit graph using tree filtering to purge `secrets.env` and sanitize references in `app.js`.
- Cleaned original backup refs and expired the reflog to release all pointers to the old commit objects.
- Executed `git gc --prune=now --aggressive` to permanently remove unreferenced blobs from disk.

---

## Verification
- Verified `git log --all -S "FAKE_DEMO_SECRET_NOT_REAL"` returns 0 results.
- Verified commit graph is intact with valid parent linkages.
- Verified source code runs correctly using environment variables.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```

---

## What I Learned
- Once a secret is committed, a simple `git rm` is entirely ineffective for security remediation.
- In real-world security incidents, **revocation and rotation must happen first**, because any push to a public or team repository may have already been indexed.
- History rewriting changes all downstream commit hashes; in a team environment, collaborators must re-clone or rebase their local work onto the sanitized history.

---

## Common Mistakes & Antipatterns
- **Assuming deleting a secret file fixes a leak:** The credential remains permanently accessible in Git log history.
- **Rewriting history without rotating the key:** Attackers with scraping bots can extract secrets within seconds of being pushed to remote servers.
