#!/bin/bash
set -euo pipefail

PRIVATE_REPO="$HOME/Workspace/app_portfolio/bagacam"
PUBLIC_REPO="$HOME/Workspace/app_portfolio/bagacam-public"

echo "=== Syncing bagacam to bagacam-public ==="

cd "$PRIVATE_REPO"
if [[ -n $(git status --porcelain) ]]; then
    echo "Error: Private repo has uncommitted changes"; exit 1
fi

cd "$PUBLIC_REPO"
if [[ -n $(git status --porcelain) ]]; then
    echo "Error: Public repo has uncommitted changes"; exit 1
fi

rsync -av --delete \
    --exclude='.git' \
    --exclude='node_modules' \
    --exclude='.terragrunt-cache' \
    --exclude='.terraform' \
    --exclude='*.tfstate*' \
    --exclude='.env.local' \
    --exclude='.venv' \
    --exclude='dist' \
    --exclude='infrastructure/config/app_config.yaml' \
    --exclude='infrastructure/config/app_config.example.yaml' \
    --exclude='infrastructure/environments/*/secrets.auto.tfvars.sops.yaml' \
    --exclude='infrastructure/environments/*/secrets.auto.tfvars.sops.example.yaml' \
    --exclude='scripts/sync-to-public.sh' \
    --exclude='.beads' \
    --exclude='.claude/settings.local.json' \
    --exclude='.specstory' \
    --exclude='planning' \
    "$PRIVATE_REPO/" "$PUBLIC_REPO/"

cd "$PUBLIC_REPO"
if [[ -n $(git status --porcelain) ]]; then
    git add .
    echo "Enter commit message for public repo:"
    read -r COMMIT_MSG
    git commit -m "$COMMIT_MSG"
    git push origin main
    echo "=== Sync complete ==="
else
    echo "=== No changes to sync ==="
fi
