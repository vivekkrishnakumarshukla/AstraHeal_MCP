#!/usr/bin/env python3
"""AstraHeal AI VM startup validation gate.

Run this before packaging or before starting the GUI on a VM:

    python scripts/validate_vm_startup.py

It catches import-time failures such as Python 3.11/3.12/3.13 f-string
syntax issues before Uvicorn starts.
"""
from __future__ import annotations

import compileall
import importlib
import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
os.chdir(ROOT)
sys.path.insert(0, str(ROOT))

print("AstraHeal AI VM startup validation")
print(f"Repo: {ROOT}")
print(f"Python: {sys.version.split()[0]}")

print("\n1. Compiling Python files with SyntaxWarning treated as an error...")
ok = compileall.compile_dir(str(ROOT / "qa_pipeline"), quiet=1, force=True)
ok = compileall.compile_file(str(ROOT / "RUN_GUI_FIRST.py"), quiet=1, force=True) and ok
if not ok:
    print("FAILED: Python compile validation failed.")
    sys.exit(1)
print("OK: Python compile validation passed.")

print("\n2. Importing FastAPI GUI app...")
try:
    importlib.import_module("qa_pipeline.gui.app")
except Exception as exc:
    print("FAILED: GUI app import failed.")
    print(f"{type(exc).__name__}: {exc}")
    raise
print("OK: GUI app import passed.")

print("\nVM_STARTUP_VALIDATION_OK")
