"""
Verification and Validation Utility for Git & GitHub Engineering Laboratory.
Validates markdown links, checks experiment structure, and executes sandboxes.
"""

import os
import sys
import re
import subprocess
import argparse
from pathlib import Path

REQUIRED_SECTIONS = [
    "## Objective",
    "## Theoretical Background",
    "## The \"Break\" Scenario",
    "## Prerequisites",
    "## Setup",
    "## Step-by-Step Procedure",
    "## Commands Executed",
    "## Expected Result",
    "## Actual Observed Output",
    "## Recovery & Resolution",
    "## What I Learned",
    "## Common Mistakes & Antipatterns",
    "## Cleanup"
]

def check_markdown_links(root_dir: Path) -> bool:
    print("[+] Checking markdown link integrity...")
    has_errors = False
    md_files = list(root_dir.rglob("*.md"))
    
    link_pattern = re.compile(r'\[([^\]]+)\]\(([^)]+)\)')

    for md_file in md_files:
        # Skip git or sandbox directories
        if ".git" in md_file.parts or "sandbox" in md_file.parts:
            continue
            
        content = md_file.read_text(encoding="utf-8")
        for match in link_pattern.finditer(content):
            link_text, raw_target = match.groups()
            target = raw_target.split("#")[0].strip()
            
            # Skip empty, web URLs, or anchor-only links
            if not target or target.startswith("http://") or target.startswith("https://") or target.startswith("mailto:"):
                continue
                
            # Handle relative targets
            target_path = (md_file.parent / target).resolve()
            if not target_path.exists():
                print(f"  [ERROR] Broken link in {md_file.relative_to(root_dir)}: '{raw_target}' -> {target_path}")
                has_errors = True

    if not has_errors:
        print("  [SUCCESS] All internal markdown links are valid.")
    return not has_errors

def check_experiment_structures(root_dir: Path) -> bool:
    print("[+] Checking experiment structure standards for completed READMEs...")
    has_errors = False
    readme_files = list((root_dir / "experiments").rglob("README.md"))

    for readme_path in readme_files:
        if "sandbox" in readme_path.parts:
            continue
            
        content = readme_path.read_text(encoding="utf-8")
        for section in REQUIRED_SECTIONS:
            if section not in content:
                print(f"  [ERROR] Missing section '{section}' in {readme_path.relative_to(root_dir)}")
                has_errors = True

    if not has_errors:
        print(f"  [SUCCESS] All {len(readme_files)} experiment documentation files adhere to standards.")
    return not has_errors

def run_experiment_sandboxes(root_dir: Path) -> bool:
    print("[+] Running experiment sandboxes to verify execution and cleanup...")
    exp_dirs = sorted([p for p in (root_dir / "experiments").rglob("EXP-*") if p.is_dir()])
    has_errors = False
    tested_count = 0

    for exp_dir in exp_dirs:
        setup_script = exp_dir / "setup.ps1"
        if not setup_script.exists():
            continue

        tested_count += 1
        print(f"  -> Testing sandbox initialization for {exp_dir.name}...")
        try:
            # Execute PowerShell setup script
            result = subprocess.run(
                ["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(setup_script.resolve())],
                cwd=str(exp_dir),
                capture_output=True,
                text=True,
                timeout=60
            )
            if result.returncode != 0:
                print(f"  [ERROR] setup.ps1 failed in {exp_dir.name}:\n{result.stderr}")
                has_errors = True
            else:
                print(f"  [OK] setup.ps1 initialized {exp_dir.name} successfully.")
                
            # Cleanup sandbox
            sandbox_dir = exp_dir / "sandbox"
            if sandbox_dir.exists():
                subprocess.run(
                    ["powershell", "-NoProfile", "-Command", f'Remove-Item -Path "{sandbox_dir}" -Recurse -Force -ErrorAction SilentlyContinue'],
                    capture_output=True
                )
                print(f"  [OK] Cleaned up sandbox for {exp_dir.name}.")
        except Exception as e:
            print(f"  [ERROR] Exception executing {exp_dir.name}: {e}")
            has_errors = True

    print(f"  [SUMMARY] Tested {tested_count} experiment setup script(s).")
    return not has_errors

def main():
    parser = argparse.ArgumentParser(description="Git Lab Verification Utility")
    parser.add_argument("--check-links", action="store_true", help="Validate internal markdown links")
    parser.add_argument("--check-structure", action="store_true", help="Validate experiment documentation sections")
    parser.add_argument("--run-sandboxes", action="store_true", help="Execute setup scripts in sandboxes")
    parser.add_argument("--all", action="store_true", help="Run full suite of checks")

    args = parser.parse_args()
    root_dir = Path(__file__).resolve().parent.parent

    if len(sys.argv) == 1 or args.all:
        link_ok = check_markdown_links(root_dir)
        struct_ok = check_experiment_structures(root_dir)
        sand_ok = run_experiment_sandboxes(root_dir)
        if link_ok and struct_ok and sand_ok:
            print("\n[SUCCESS] All repository validation checks passed successfully.")
            sys.exit(0)
        else:
            print("\n[FAILURE] Validation checks reported errors.")
            sys.exit(1)

    if args.check_links and not check_markdown_links(root_dir):
        sys.exit(1)
    if args.check_structure and not check_experiment_structures(root_dir):
        sys.exit(1)
    if args.run_sandboxes and not run_experiment_sandboxes(root_dir):
        sys.exit(1)

if __name__ == "__main__":
    main()
