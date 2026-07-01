#!/usr/bin/env bash
set -euo pipefail
export AIQA_VDI_MODE=true
export AIQA_RUNTIME_MODE=gui-first-vdi
export PYTHONUTF8=1
export PYTHONIOENCODING=utf-8
cd "$(dirname "$0")"
python3 RUN_GUI_FIRST.py
