#!/usr/bin/env bash
set -euo pipefail
if ! command -v codex >/dev/null 2>&1; then
  echo "Codex CLI not found. Install it first, then rerun this script."
  echo "Common install option: npm install -g @openai/codex"
  exit 1
fi
codex login status || codex login
codex login status
