#!/usr/bin/env bash
set -Eeuo pipefail

PERSONAL="$HOME/semiconductor"
INSTRUCTOR="$HOME/Configuration"
SNAPSHOT="$PERSONAL/class_work/Configuration"
SSH_KEY="$HOME/.ssh/id_ed25519_new"

export GIT_TERMINAL_PROMPT=0
export GIT_SSH_COMMAND="ssh -o BatchMode=yes -o IdentitiesOnly=yes -i \"$SSH_KEY\""

fail() {
    echo "ERROR: $*" >&2
    exit 1
}

echo "=== Class-work synchronization ==="

[[ -d "$PERSONAL/.git" ]] || fail "Personal repository not found."
[[ -d "$INSTRUCTOR/.git" ]] || fail "Instructor repository not found."
[[ -f "$SSH_KEY" ]] || fail "SSH key not found."

check_remote() {
    local repo="$1"
    local label="$2"
    local url

    url="$(git -C "$repo" remote get-url origin 2>/dev/null)" ||
        fail "$label has no origin remote."

    case "$url" in
        git@github.com:*|ssh://git@github.com/*) ;;
        *) fail "$label is not configured for SSH. Fix its origin remote first." ;;
    esac
}

check_remote "$PERSONAL" "Personal repository"
check_remote "$INSTRUCTOR" "Instructor repository"

branch="$(git -C "$PERSONAL" branch --show-current)"
[[ "$branch" == "main" ]] || fail "Switch personal repository to main first."

if [[ -n "$(git -C "$INSTRUCTOR" status --porcelain)" ]]; then
    fail "Instructor repository has local changes."
fi

echo "[1/5] Pulling instructor updates..."
git -C "$INSTRUCTOR" pull --ff-only

echo "[2/5] Synchronizing Configuration..."
mkdir -p "$SNAPSHOT"

rsync -a --delete \
    --exclude='.git/' \
    --exclude='xrun.key' \
    "$INSTRUCTOR/" "$SNAPSHOT/"

# Remove previously exposed tokens from instructor notes.
for file in Git_cloning.txt Git_pulling.txt; do
    if [[ -f "$SNAPSHOT/$file" ]]; then
        sed -E -i \
          's/(github_pat_|gh[pousr]_|gho_)[A-Za-z0-9_]+/[REDACTED_GITHUB_TOKEN]/g' \
          "$SNAPSHOT/$file"
    fi
done

cd "$PERSONAL"

echo "[3/5] Staging changes..."
git rm --cached --ignore-unmatch -- ':(glob)**/xrun.key' >/dev/null 2>&1 || true
git add -A

if git diff --cached --quiet; then
    echo "No new changes to upload."
    exit 0
fi

# Security checks before committing.
if ! git diff --cached --quiet -G '(github_pat_|gh[pousr]_|gho_)[A-Za-z0-9_]+'; then
    fail "Possible GitHub token detected. Inspect: git diff --cached"
fi

if git diff --cached --name-only | grep -Eq '(^|/)xrun\.key$'; then
    fail "xrun.key detected. Nothing pushed."
fi

git diff --cached --check

echo "[4/5] Creating commit..."
git commit -m "Update class work $(date +%F)"

echo "[5/5] Pulling remote changes and pushing..."
git pull --rebase origin main
git push origin main

echo "======================================"
echo "SUCCESS: Class work uploaded to GitHub."
echo "======================================"
EOF

chmod +x ~/semiconductor/scripts/sync_after_class.sh
