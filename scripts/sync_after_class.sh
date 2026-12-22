#!/usr/bin/env bash
set -Eeuo pipefail

PERSONAL="$HOME/semiconductor"
CONFIGURATION="$HOME/Configuration"
BATCH03="$HOME/BATCH03"

DEST_CONFIG="$PERSONAL/class_work/Configuration"
DEST_BATCH03="$PERSONAL/class_work/BATCH03"

SSH_KEY="$HOME/.ssh/id_ed25519_new"

fail() {
    echo "ERROR: $*" >&2
    exit 1
}

echo "=== VLSI class-work synchronization ==="

[[ -d "$PERSONAL/.git" ]] || fail "Personal Git repository not found: $PERSONAL"
[[ -d "$CONFIGURATION" ]] || fail "Instructor Configuration folder not found: $CONFIGURATION"
[[ -d "$BATCH03" ]] || fail "BATCH03 folder not found: $BATCH03"
[[ -f "$SSH_KEY" ]] || fail "GitHub SSH key not found: $SSH_KEY"

export GIT_TERMINAL_PROMPT=0
export GIT_SSH_COMMAND="ssh -o BatchMode=yes -o IdentitiesOnly=yes -i \"$SSH_KEY\""

cd "$PERSONAL"

branch="$(git branch --show-current)"
[[ "$branch" == "main" ]] || fail "Switch the semiconductor repository to main first."

# Allow only this script itself to be locally modified (e.g. when installing an update).
# Stop if any other personal-repository changes are present.
status="$(git status --porcelain --untracked-files=all)"
while IFS= read -r line; do
    [[ -z "$line" ]] && continue
    changed_path="${line:3}"
    [[ "$changed_path" == "scripts/sync_after_class.sh" ]] || {
        echo "Uncommitted change: $line" >&2
        fail "Commit or stash other changes in semiconductor before running this script."
    }
done <<< "$status"

# Commit a locally installed script update before pulling the latest main branch.
git add -- scripts/sync_after_class.sh
if ! git diff --cached --quiet -- scripts/sync_after_class.sh; then
    git commit -m "Update class-work synchronization script"
fi

echo "[1/5] Updating the personal repository..."
git pull --rebase origin main

echo "[2/5] Copying instructor Configuration..."
mkdir -p "$DEST_CONFIG"
rsync -a --delete \
    --exclude='.git/' \
    --exclude='xrun.key' \
    "$CONFIGURATION/" "$DEST_CONFIG/"

echo "[3/5] Copying BATCH03..."
mkdir -p "$DEST_BATCH03"
rsync -a --delete \
    --exclude='.git/' \
    --exclude='xrun.key' \
    "$BATCH03/" "$DEST_BATCH03/"

# Redact known GitHub PAT patterns in the instructor setup notes.
for file in \
    "$DEST_CONFIG/Git_cloning.txt" \
    "$DEST_CONFIG/Git_pulling.txt"; do
    if [[ -f "$file" ]]; then
        sed -E -i \
          's/(github_pat_|gh[pousr]_|gho_)[A-Za-z0-9_]+/[REDACTED_GITHUB_TOKEN]/g' \
          "$file"
    fi
done

# Keep Cadence license keys out of Git.
touch "$PERSONAL/.gitignore"
grep -qxF '**/xrun.key' "$PERSONAL/.gitignore" || \
    echo '**/xrun.key' >> "$PERSONAL/.gitignore"

echo "[4/5] Staging and checking copied files..."
git rm --cached --ignore-unmatch -- ':(glob)**/xrun.key' >/dev/null 2>&1 || true
git add -A -- class_work .gitignore

if ! git diff --cached --quiet -G '(github_pat_|gh[pousr]_|gho_)[A-Za-z0-9_]+'; then
    echo "Potential GitHub token found in staged files:" >&2
    git diff --cached --name-only >&2
    fail "No class-work commit or push performed. Remove the token(s) and rerun."
fi

if git diff --cached --name-only | grep -Eq '(^|/)xrun\.key$'; then
    fail "xrun.key is staged. No push performed."
fi

git diff --cached --check

if git diff --cached --quiet; then
    echo "No new class-work changes to commit."
    exit 0
fi

echo "[5/5] Committing and pushing..."
git commit -m "Sync Configuration and BATCH03 class work $(date +%F)"
git pull --rebase origin main
git push origin main

echo "SUCCESS: Configuration and BATCH03 synchronized and pushed."
echo "https://github.com/ibrahim-jeem/semiconductor"

