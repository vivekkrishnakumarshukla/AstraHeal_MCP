#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
echo "Repo root: $(pwd)"
test -d qa_pipeline || { echo "qa_pipeline folder not found. Run this from extracted repo root."; exit 1; }
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m pip install -e .
if command -v npm >/dev/null 2>&1; then
  (cd generated-playwright && npm install && npx playwright install chromium)
else
  echo "npm not found. Install Node.js LTS, reopen terminal, then run: cd generated-playwright && npm install && npx playwright install chromium"
fi
python -m qa_pipeline.cli doctor
echo "Install complete. Start GUI with: ./START_GUI_MAC.sh"
