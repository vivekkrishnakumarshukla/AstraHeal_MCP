#!/usr/bin/env bash
set -euo pipefail
REMOTE_URL="${1:-}"
if [ -z "$REMOTE_URL" ]; then
  echo "Usage: scripts/create_git_branches.sh <git-remote-url>"
  exit 1
fi

git init
if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "$REMOTE_URL"
else
  git remote add origin "$REMOTE_URL"
fi

git add .
git commit -m "enterprise reuse-aware base build" || true
git branch -M main
git push -u origin main

for BR in \
  phase/1-foundation-runtime \
  phase/2-source-intake-rag-testcases \
  phase/3-reuse-aware-playwright-generation \
  phase/4-review-execution-cicd \
  phase/5-failure-intelligence-self-healing \
  phase/6-reporting-governance; do
  git checkout -B "$BR" main
  echo "# $BR" > .phase-focus.md
  git add .phase-focus.md
  git commit -m "add phase focus for $BR" || true
  git push -u origin "$BR" --force
 done

git checkout main
