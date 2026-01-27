import os
import re
import sys
import subprocess
import argparse

# Patterns to search for
PATTERNS = [
    r"password\s*[:=]\s*['\"][\w@#$%^&*]{8,}['\"]",
    r"secret\s*[:=]\s*['\"][\w@#$%^&*]{8,}['\"]",
    r"api_key\s*[:=]\s*['\"][\w-]{20,}['\"]",
    r"access_key\s*[:=]\s*['\"][\w-]{20,}['\"]",
    r"token\s*[:=]\s*['\"][\w-]{20,}['\"]",
    r"AKIA[0-9A-Z]{16}",  # AWS Access Key ID
    r"AIza[0-9A-Za-z-_]{35}", # Google API Key
    r"ghp_[0-9a-zA-Z]{36}", # GitHub Personal Access Token
]

# Files/Directories to ignore
IGNORE_DIRS = [
    ".git",
    "node_modules",
    "dist",
    "build",
    "coverage",
    "__pycache__",
    ".terraform",
    ".beads",
]

IGNORE_FILES = [
    "package-lock.json",
    "scan_secrets.py", # Ignore self
    ".DS_Store",
    "secrets.auto.tfvars.sops.yaml", # Encrypted file
]

# Allowed patterns (false positives)
ALLOWED_PATTERNS = [
    r"import\.meta\.env\.",
    r"os\.environ\.get",
    r"process\.env\.",
    r"ENC\[", # SOPS encrypted values
    r"example",
    r"default-stream",
    r"raspberry-pi",
]

def is_ignored(path):
    parts = path.split(os.sep)
    for part in parts:
        if part in IGNORE_DIRS:
            return True
    if os.path.basename(path) in IGNORE_FILES:
        return True
    return False

def check_line(line, line_info):
    issues = []
    for pattern in PATTERNS:
        if re.search(pattern, line, re.IGNORECASE):
            # Check if allowed
            is_allowed = False
            for allowed in ALLOWED_PATTERNS:
                if re.search(allowed, line):
                    is_allowed = True
                    break

            if not is_allowed:
                issues.append((line_info, line.strip(), pattern))
    return issues

def scan_file(filepath):
    try:
        with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
            content = f.read()

        found_issues = []
        for line_num, line in enumerate(content.splitlines(), 1):
            line_info = f"Line {line_num}"
            found_issues.extend(check_line(line, line_info))

        return found_issues

    except Exception as e:
        print(f"Error reading {filepath}: {e}")
        return []

def scan_history():
    print("Scanning git history...")
    try:
        # Get full patch history
        process = subprocess.Popen(
            ['git', 'log', '-p', '--all'],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            errors='ignore'
        )

        found_issues = []
        current_commit = "Unknown"

        while True:
            line = process.stdout.readline()
            if not line:
                break

            if line.startswith("commit "):
                current_commit = line.strip().split(" ")[1]

            # Only check added lines
            if line.startswith("+") and not line.startswith("+++"):
                content = line[1:] # Remove +
                issues = check_line(content, f"Commit {current_commit}")
                if issues:
                    found_issues.extend(issues)

        return found_issues

    except Exception as e:
        print(f"Error scanning history: {e}")
        return []

def main():
    parser = argparse.ArgumentParser(description="Scan for secrets in codebase and git history.")
    parser.add_argument("--no-history", action="store_true", help="Skip scanning git history")
    args = parser.parse_args()

    root_dir = "."
    issues_found = False

    print(f"Scanning {os.path.abspath(root_dir)} for secrets (Current State)...")

    for root, dirs, files in os.walk(root_dir):
        # Filter ignored dirs
        dirs[:] = [d for d in dirs if not is_ignored(os.path.join(root, d))]

        for file in files:
            filepath = os.path.join(root, file)
            if is_ignored(filepath):
                continue

            issues = scan_file(filepath)
            if issues:
                print(f"\n[POTENTIAL SECRET] {filepath}:")
                for line_info, line, pattern in issues:
                    print(f"  {line_info}: {line}")
                    print(f"  Matched: {pattern}")
                issues_found = True

    if not args.no_history:
        history_issues = scan_history()
        if history_issues:
            print("\n[POTENTIAL SECRET IN HISTORY]")
            for commit_info, line, pattern in history_issues:
                print(f"  {commit_info}: {line}")
                print(f"  Matched: {pattern}")
            issues_found = True

    if issues_found:
        print("\nPossible secrets found! Please verify.")
        sys.exit(1)
    else:
        print("\nNo secrets found.")
        sys.exit(0)

if __name__ == "__main__":
    main()
