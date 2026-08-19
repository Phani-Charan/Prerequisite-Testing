# EXP-XX: Experiment Title Template

**Status:** 🟡 In Progress  
**Category:** Category Name  
**Complexity:** Intermediate  

---

## Objective
A concise statement of what this experiment demonstrates.

---

## Theoretical Background
The underlying Git concepts, data structures, references, and DAG mechanics.

---

## Real-World Scenario
A practical engineering context explaining why this situation occurs in production.

---

## The "Break" Scenario
The specific conflict, incident, or problem intentionally created in the sandbox.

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
1. Initialize the sandbox.
2. Step description.

---

## Commands Executed
```bash
# Executed commands
git status
```

---

## Expected Result
What should happen when the commands are executed.

---

## Actual Observed Output
```text
[Actual authentic terminal output recorded during execution]
```

---

## Diagnosis
Root cause analysis of the state or failure.

---

## Recovery & Resolution
Step-by-step remediation procedure.

---

## Verification
How the recovery was confirmed to be successful.

---

## Cleanup
```powershell
cd ..
Remove-Item -Path sandbox -Recurse -Force
```

---

## What I Learned
Key takeaways and engineering insights.

---

## Common Mistakes & Antipatterns
Common traps to avoid.
