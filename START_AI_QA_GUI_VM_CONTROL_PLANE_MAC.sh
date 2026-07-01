#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
echo "Agentic AI QA - VM Control Plane Mode"
echo "Open from VDI using http://<VM-IP>:8080"
python3 RUN_GUI_FIRST.py --host 0.0.0.0 --port 8080 "$@"
