from __future__ import annotations

import html
import json
import re
import shutil
from datetime import datetime
from pathlib import Path
from typing import Any

from qa_pipeline.core.commands import resolve_command, run_command
from qa_pipeline.core.paths import REPORTS_DIR
from qa_pipeline.llm.codex_cli import CodexCliProvider


_TS_ERROR_RE = re.compile(r"^(?P<file>.*?\.(?:ts|tsx|js|jsx)):(?P<line>\d+):(?P<col>\d+)\s+-\s+error\s+(?P<code>TS\d+):\s+(?P<message>.*)$", re.MULTILINE)


def _now_id() -> str:
    return datetime.now().strftime("%Y%m%d-%H%M%S")


def _safe_rel(path: Path, root: Path) -> str:
    try:
        return path.resolve().relative_to(root.resolve()).as_posix()
    except Exception:
        return path.as_posix()


def _framework_reports_dir(root: Path) -> Path:
    p = root / ".aiqa-history" / "reports"
    p.mkdir(parents=True, exist_ok=True)
    return p


def _solution_reports_dir() -> Path:
    p = REPORTS_DIR / "existing-framework"
    p.mkdir(parents=True, exist_ok=True)
    return p


def _tail(value: str, limit: int = 12000) -> str:
    value = value or ""
    return value[-limit:]


def _read_package_json(root: Path) -> tuple[dict[str, Any] | None, str]:
    package_file = root / "package.json"
    if not package_file.exists():
        return None, "package.json not found in framework root. Select the correct Playwright framework folder."
    try:
        return json.loads(package_file.read_text(encoding="utf-8", errors="replace")), ""
    except Exception as exc:
        return None, f"package.json exists but could not be parsed: {type(exc).__name__}: {exc}"


def extract_typescript_errors(output: str) -> list[dict[str, Any]]:
    errors: list[dict[str, Any]] = []
    for m in _TS_ERROR_RE.finditer(output or ""):
        errors.append({
            "file": (m.group("file") or "").replace("\\", "/"),
            "line": int(m.group("line") or 0),
            "column": int(m.group("col") or 0),
            "code": m.group("code") or "",
            "message": (m.group("message") or "").strip(),
        })
    return errors


def _write_report(root: Path, payload: dict[str, Any]) -> dict[str, str]:
    title = "MCP Readiness Preflight"
    status = "PASS" if payload.get("ok") else ("ACTION REQUIRED" if payload.get("action_required") else "WARNING")
    checks = payload.get("checks") or {}
    errors = payload.get("typescript_errors") or []
    recommended = payload.get("recommended_user_message") or payload.get("message") or ""

    def check_row(name: str, data: Any) -> str:
        if not isinstance(data, dict):
            data = {"value": data}
        ok = data.get("ok")
        badge = "PASS" if ok is True else ("FAIL" if ok is False else "INFO")
        cls = "ok" if ok is True else ("bad" if ok is False else "info")
        msg = html.escape(str(data.get("message") or data.get("error") or data.get("value") or ""))
        return f"<tr><td>{html.escape(name)}</td><td><span class='{cls}'>{badge}</span></td><td>{msg}</td></tr>"

    err_rows = "".join(
        f"<tr><td>{html.escape(str(e.get('file','')))}</td><td>{e.get('line','')}</td><td>{html.escape(str(e.get('code','')))}</td><td>{html.escape(str(e.get('message','')))}</td></tr>"
        for e in errors
    ) or "<tr><td colspan='4'>No TypeScript errors parsed.</td></tr>"
    body_json = html.escape(json.dumps(payload, indent=2, ensure_ascii=False))
    html_text = f"""<!doctype html>
<html><head><meta charset='utf-8'/><title>{title}</title>
<style>
body{{font-family:Segoe UI,Arial,sans-serif;margin:24px;background:#f8fafc;color:#111827}}.card{{background:white;border:1px solid #dbe3ef;border-radius:14px;padding:18px;margin:14px 0;box-shadow:0 1px 3px #0001}}table{{border-collapse:collapse;width:100%}}td,th{{border:1px solid #dbe3ef;padding:8px;text-align:left;vertical-align:top}}th{{background:#e2e8f0}}pre{{white-space:pre-wrap;background:#0f172a;color:#d1fae5;border-radius:10px;padding:14px;overflow:auto;max-height:520px}}.ok{{background:#dcfce7;color:#166534;padding:4px 8px;border-radius:999px;font-weight:700}}.bad{{background:#fee2e2;color:#991b1b;padding:4px 8px;border-radius:999px;font-weight:700}}.info{{background:#dbeafe;color:#1e40af;padding:4px 8px;border-radius:999px;font-weight:700}}.warn{{background:#fef3c7;color:#92400e;padding:4px 8px;border-radius:999px;font-weight:700}}
</style></head><body>
<h1>{title}</h1>
<div class='card'><h2>Status: <span class='{'ok' if payload.get('ok') else 'bad'}'>{html.escape(status)}</span></h2><p>{html.escape(recommended)}</p></div>
<div class='card'><h2>Checks</h2><table><tr><th>Check</th><th>Status</th><th>Message</th></tr>{''.join(check_row(k, v) for k, v in checks.items())}</table></div>
<div class='card'><h2>Parsed TypeScript Errors</h2><table><tr><th>File</th><th>Line</th><th>Code</th><th>Message</th></tr>{err_rows}</table></div>
<div class='card'><h2>Next actions shown to user</h2><ul>{''.join('<li>'+html.escape(str(x))+'</li>' for x in (payload.get('next_actions') or []))}</ul></div>
<div class='card'><h2>Raw JSON</h2><pre>{body_json}</pre></div>
</body></html>"""
    fdir = _framework_reports_dir(root)
    sdir = _solution_reports_dir()
    files = {
        "framework_html": str(fdir / "mcp-readiness-preflight.html"),
        "framework_json": str(fdir / "mcp-readiness-preflight.json"),
        "solution_html": str(sdir / "mcp-readiness-preflight.html"),
        "solution_json": str(sdir / "mcp-readiness-preflight.json"),
    }
    for key, path_s in files.items():
        p = Path(path_s)
        p.parent.mkdir(parents=True, exist_ok=True)
        if key.endswith("html"):
            p.write_text(html_text, encoding="utf-8")
        else:
            p.write_text(json.dumps(payload, indent=2, ensure_ascii=False), encoding="utf-8")
    return files


def run_mcp_readiness_preflight(framework_path: str, project: str = "auto", browser: str = "chromium", run_build: bool = True, run_test_list: bool = True, check_browser: bool = True) -> dict[str, Any]:
    root = Path(framework_path or ".").expanduser()
    if not root.is_absolute():
        root = root.resolve()
    payload: dict[str, Any] = {
        "ok": False,
        "stage": "mcp_readiness_preflight",
        "framework_path": str(root),
        "checks": {},
        "typescript_errors": [],
        "next_actions": [],
    }
    if not root.exists() or not root.is_dir():
        payload["checks"]["framework_path"] = {"ok": False, "message": "Framework path does not exist or is not a folder."}
        payload["action_required"] = True
        payload["message"] = "MCP readiness preflight failed because the framework path is invalid."
        payload["recommended_user_message"] = "Please select the actual Playwright framework root folder and retry MCP assist."
        payload["next_actions"] = ["Correct the framework_path in GUI.", "Retry Prepare Playwright MCP assist."]
        payload["report_files"] = _write_report(root if root.exists() else Path.cwd(), payload)
        return payload

    payload["checks"]["framework_path"] = {"ok": True, "message": "Framework path exists."}
    package, package_error = _read_package_json(root)
    if package is None:
        payload["checks"]["package_json"] = {"ok": False, "message": package_error}
        payload["action_required"] = True
        payload["message"] = "MCP readiness preflight cannot continue because package.json is missing or invalid."
        payload["recommended_user_message"] = package_error
        payload["next_actions"] = ["Select correct framework root folder.", "Cancel MCP prepare until package.json is available."]
        payload["report_files"] = _write_report(root, payload)
        return payload

    scripts = package.get("scripts") if isinstance(package.get("scripts"), dict) else {}
    payload["checks"]["package_json"] = {"ok": True, "message": "package.json found and parsed."}
    payload["scripts"] = scripts
    npm_ok = resolve_command("npm") is not None
    npx_ok = resolve_command("npx") is not None
    payload["checks"]["npm"] = {"ok": npm_ok, "message": "npm found." if npm_ok else "npm not found. Install Node.js LTS and reopen terminal."}
    payload["checks"]["npx"] = {"ok": npx_ok, "message": "npx found." if npx_ok else "npx not found. Install Node.js LTS and reopen terminal."}
    if not npm_ok or not npx_ok:
        payload["action_required"] = True
        payload["message"] = "MCP readiness preflight failed because Node/npm/npx is unavailable."
        payload["recommended_user_message"] = "Install Node.js LTS on this VM/worker and reopen the terminal before preparing MCP assist."
        payload["next_actions"] = ["Install Node.js LTS.", "Run node -v, npm -v, npx --version.", "Retry MCP assist."]
        payload["report_files"] = _write_report(root, payload)
        return payload

    if run_build:
        if "build" in scripts:
            build = run_command(["npm", "run", "build"], cwd=root, timeout=240)
            build_text = (build.stdout or "") + "\n" + (build.stderr or "") + "\n" + (build.error or "")
            errors = extract_typescript_errors(build_text)
            payload["typescript_errors"] = errors
            payload["checks"]["npm_run_build"] = {
                "ok": build.ok,
                "message": "npm run build passed." if build.ok else f"npm run build failed with {len(errors) or 'unparsed'} TypeScript/build error(s).",
                "command": build.command,
                "returncode": build.returncode,
                "stdout_tail": _tail(build.stdout),
                "stderr_tail": _tail(build.stderr or build.error),
            }
            if not build.ok:
                payload["action_required"] = True
                payload["stage"] = "mcp_preflight_build_failed"
                payload["message"] = f"MCP assist cannot start cleanly because npm run build failed with {len(errors) or 'build'} error(s)."
                payload["recommended_user_message"] = "Framework TypeScript build failed. Choose Fix with Codex to apply a focused build-fix patch, Continue MCP without build only for exploratory evidence, or Cancel and fix manually."
                payload["next_actions"] = [
                    "Fix with Codex: AI will patch only the listed TypeScript/build errors and create backup/history.",
                    "Continue MCP without build: use only if you need exploratory browser evidence and accept that framework readiness is not clean.",
                    "Cancel: no MCP preparation and no file changes.",
                ]
                payload["report_files"] = _write_report(root, payload)
                return payload
        else:
            payload["checks"]["npm_run_build"] = {"ok": None, "message": "No build script in package.json. Skipped npm run build."}

    if run_test_list:
        args = ["npx", "playwright", "test", "--list"]
        if project and project != "auto":
            args.append(f"--project={project}")
        listing = run_command(args, cwd=root, timeout=180)
        payload["checks"]["playwright_test_list"] = {
            "ok": listing.ok,
            "message": "npx playwright test --list passed." if listing.ok else "npx playwright test --list failed. Framework may have config/import/test discovery issues.",
            "command": listing.command,
            "returncode": listing.returncode,
            "stdout_tail": _tail(listing.stdout),
            "stderr_tail": _tail(listing.stderr or listing.error),
        }
        if not listing.ok:
            payload["action_required"] = True
            payload["stage"] = "mcp_preflight_test_list_failed"
            payload["message"] = "MCP assist cannot start cleanly because Playwright test discovery failed."
            payload["recommended_user_message"] = "Playwright could not list tests. Choose Fix with Codex if this is a config/import issue, Continue MCP without build for exploratory evidence, or Cancel."
            payload["next_actions"] = ["Fix framework config/import/test discovery issue.", "Run npx playwright test --list manually to confirm.", "Retry MCP assist after list passes."]
            payload["report_files"] = _write_report(root, payload)
            return payload

    if check_browser:
        dry = run_command(["npx", "playwright", "install", "--dry-run", browser or "chromium"], cwd=root, timeout=180)
        payload["checks"]["playwright_browser_check"] = {
            "ok": dry.ok,
            "message": "Playwright browser install dry-run passed." if dry.ok else f"Playwright browser check failed for {browser or 'chromium'}. Run npx playwright install {browser or 'chromium'}." ,
            "command": dry.command,
            "returncode": dry.returncode,
            "stdout_tail": _tail(dry.stdout, 4000),
            "stderr_tail": _tail(dry.stderr or dry.error, 4000),
        }
        if not dry.ok:
            payload["action_required"] = True
            payload["stage"] = "mcp_preflight_browser_check_failed"
            payload["message"] = "MCP assist cannot start cleanly because Playwright browser readiness check failed."
            payload["recommended_user_message"] = f"Run npx playwright install {browser or 'chromium'} on the VM/worker where browser execution happens, then retry."
            payload["next_actions"] = [f"Run npx playwright install {browser or 'chromium'}.", "Retry MCP assist."]
            payload["report_files"] = _write_report(root, payload)
            return payload

    payload["ok"] = True
    payload["action_required"] = False
    payload["stage"] = "mcp_readiness_preflight_passed"
    payload["message"] = "MCP readiness preflight passed. package.json, build/list/browser checks are ready enough for MCP assist."
    payload["recommended_user_message"] = "MCP assist can proceed. Playwright Test remains the deterministic runner; MCP provides browser/accessibility evidence for RCA/self-healing."
    payload["next_actions"] = ["Continue with Playwright MCP assist.", "Run failed element RCA if a test has failed."]
    payload["report_files"] = _write_report(root, payload)
    return payload


def _backup_files(root: Path, files: list[str]) -> dict[str, Any]:
    stamp = _now_id()
    backup_root = root / ".aiqa-history" / "backups" / f"mcp-build-fix-{stamp}"
    backup_root.mkdir(parents=True, exist_ok=True)
    copied = []
    skipped = []
    for rel in sorted(set(files)):
        rel_norm = rel.replace("\\", "/").lstrip("/")
        src = root / rel_norm
        if not src.exists() or not src.is_file():
            skipped.append(rel_norm)
            continue
        dest = backup_root / rel_norm
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dest)
        copied.append(rel_norm)
    return {"backup_root": str(backup_root), "copied": copied, "skipped": skipped}


def fix_mcp_preflight_build_errors_with_ai(framework_path: str, provider: str = "codex", model: str = "", project: str = "auto", browser: str = "chromium", human_instruction: str = "") -> dict[str, Any]:
    root = Path(framework_path or ".").expanduser()
    if not root.is_absolute():
        root = root.resolve()
    pre = run_mcp_readiness_preflight(str(root), project=project, browser=browser, run_build=True, run_test_list=False, check_browser=False)
    provider = (provider or "codex").strip().lower()
    errors = pre.get("typescript_errors") or []
    files = [str(e.get("file")) for e in errors if e.get("file")]
    backup = _backup_files(root, files)
    result: dict[str, Any] = {
        "ok": False,
        "stage": "mcp_preflight_ai_fix",
        "provider": provider,
        "framework_path": str(root),
        "preflight_before": pre,
        "backup": backup,
        "changed_files": [],
    }
    if not errors and not pre.get("action_required"):
        result.update({"ok": True, "message": "No build errors found. MCP preflight is already clean."})
        result["report_files"] = _write_report(root, {**result, "checks": {"ai_fix": {"ok": True, "message": result["message"]}}, "typescript_errors": []})
        return result
    if provider != "codex":
        result.update({
            "ok": False,
            "message": "Automatic file patching is currently supported through Codex CLI. OpenAI/DeepSeek/Ollama can be used for guidance, but Codex is recommended for applying local workspace fixes.",
            "next_actions": ["Select Codex CLI provider and run Fix with Codex.", "Or fix the listed TypeScript errors manually and retry MCP assist."],
        })
        result["report_files"] = _write_report(root, {**result, "checks": {"ai_fix": {"ok": False, "message": result["message"]}}, "typescript_errors": errors})
        return result
    codex = CodexCliProvider(root, timeout_seconds=600)
    if not codex.is_available():
        result.update({"ok": False, "message": "Codex CLI is not available in PATH. Install/login Codex or fix the TypeScript errors manually."})
        result["report_files"] = _write_report(root, {**result, "checks": {"codex": {"ok": False, "message": result["message"]}}, "typescript_errors": errors})
        return result

    error_block = json.dumps(errors, indent=2, ensure_ascii=False)
    build_check = (pre.get("checks", {}).get("npm_run_build", {}) or {})
    build_output_tail = (build_check.get("stdout_tail", "") + chr(10) + build_check.get("stderr_tail", ""))
    build_output_block = json.dumps(build_output_tail, ensure_ascii=False)[:12000]
    prompt = f"""
You are Codex running inside an existing enterprise Playwright TypeScript automation framework.

Task: Fix only the TypeScript/build errors that block MCP readiness. Do not refactor unrelated files.

Strict rules:
- Modify only the files listed in the TypeScript errors unless a direct import/type helper in the same framework layer is absolutely required.
- Do not add test.skip, test.only, test.fixme, or weaken assertions to hide failures.
- Do not remove business validation.
- Preserve existing Page Object Model and framework style.
- Prefer minimal TypeScript-safe fixes.
- For Element.offsetParent errors, cast Element to HTMLElement before using offsetParent.
- For catch variables of type unknown, convert safely with: const message = error instanceof Error ? error.message : String(error)
- For page.locator("a", "b") misuse, use getByText(/.../i) or locator().or(...) as appropriate.
- After patching, run npm run build and report the result.

Human instruction, if any:
{human_instruction or "No extra human instruction."}

Parsed TypeScript errors:
{error_block}

Build output tail:
{build_output_block}
""".strip()
    ai = codex.run(prompt)
    result["ai"] = {"ok": ai.ok, "stdout": _tail(ai.stdout, 16000), "stderr": _tail(ai.stderr, 16000), "exit_code": ai.exit_code}
    changed = []
    for rel in backup.get("copied") or []:
        src = root / rel
        old = Path(backup["backup_root"]) / rel
        try:
            if src.exists() and old.exists() and src.read_bytes() != old.read_bytes():
                changed.append(rel)
        except Exception:
            pass
    result["changed_files"] = changed
    after = run_mcp_readiness_preflight(str(root), project=project, browser=browser, run_build=True, run_test_list=True, check_browser=True)
    result["preflight_after"] = after
    result["ok"] = bool(ai.ok and after.get("ok"))
    if result["ok"]:
        result["message"] = "Codex fixed the build/list readiness issue and MCP preflight now passes. You can prepare MCP assist again."
    elif ai.ok and changed:
        result["message"] = "Codex applied changes, but MCP preflight still reports issues. Review changed_files and remaining errors before continuing."
    else:
        result["message"] = "Codex could not complete the MCP readiness fix. Review the preflight report and apply manual corrections or provide human guidance."
    result["report_files"] = _write_report(root, {**result, "checks": {"ai_fix": {"ok": result["ok"], "message": result["message"]}}, "typescript_errors": (after.get("typescript_errors") or errors)})
    return result
