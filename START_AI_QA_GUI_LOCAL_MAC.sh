#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
echo "Agentic AI QA - Local PC Mode"
python3 RUN_GUI_FIRST.py --host 127.0.0.1 --port 8080 "$@"
