#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
test -d qa_pipeline || { echo "qa_pipeline folder not found. Run this from extracted repo root."; exit 1; }
[ -f .venv/bin/activate ] && source .venv/bin/activate
export PYTHONPATH="$(pwd)"
python -m qa_pipeline.cli serve-gui --host 127.0.0.1 --port 8080
