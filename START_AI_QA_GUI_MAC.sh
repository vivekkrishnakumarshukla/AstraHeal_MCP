#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if command -v python3 >/dev/null 2>&1; then
  python3 RUN_GUI_FIRST.py "$@"
else
  python RUN_GUI_FIRST.py "$@"
fi
