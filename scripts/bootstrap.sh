#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

echo "Repo root: $REPO_ROOT"
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m pip install -e .

if ! command -v npm >/dev/null 2>&1; then
  echo "WARNING: npm not found in PATH. Install Node.js LTS, then reopen terminal. Skipping Playwright npm install."
else
  cd generated-playwright
  npm install
  npx playwright install chromium
  cd "$REPO_ROOT"
fi

python -m qa_pipeline.cli doctor
