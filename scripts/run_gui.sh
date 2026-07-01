#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"
HOST=${GUI_HOST:-127.0.0.1}
PORT=${GUI_PORT:-8080}
python -m qa_pipeline.cli serve-gui --host "$HOST" --port "$PORT"
