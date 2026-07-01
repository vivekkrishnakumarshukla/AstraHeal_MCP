# Playwright TypeScript Generator

Focused Module 2 for new/existing Playwright TypeScript framework generation, execution, RCA, self-healing and failed-only reruns.

## Runtime support

This module supports both runtime engines:

- Docker Runtime
- No-Docker Host Runtime

It also supports both deployment styles:

- Local PC
- VM Control Plane
- Hybrid VM + VDI Agent

## Start on Windows

```powershell
START_MODULE_GUI_WINDOWS.cmd
```

Open:

```text
http://127.0.0.1:8080
```

## No-Docker Host Runtime first-time setup

```powershell
powershell -ExecutionPolicy Bypass -File scripts\host-runtime\INSTALL_HOST_RUNTIME_WINDOWS.ps1 -All
powershell -ExecutionPolicy Bypass -File scripts\host-runtime\CHECK_HOST_RUNTIME_WINDOWS.ps1
```

## Local PC setup

1. Extract to `C:\AI_QA\Playwright_TypeScript_Generator`.
2. Run `START_MODULE_GUI_WINDOWS.cmd`.
3. Open `http://127.0.0.1:8080`.
4. Select Runtime Mode: `Local PC`.
5. Select Runtime Engine: `No-Docker Host Runtime` or `Docker Runtime`.
6. Save runtime mode and run readiness checks.
7. Use the module-specific GUI controls only.

## VM/VDI setup

1. Extract full module repo on VM.
2. Run `START_MODULE_GUI_VM_WINDOWS.cmd` on VM.
3. Open from VDI: `http://<VM-IP>:8080`.
4. Select Runtime Mode: `Hybrid VM + VDI Agent`.
5. Select Runtime Engine: `No-Docker Host Runtime` or `Docker Runtime`.
6. Use Runner Agents only when browser/Codex execution must happen on the VDI.

## Important

This module is decoupled at GUI/workflow level but still keeps the enterprise shared core, including runtime mode, VM/VDI messaging, Codex/Ollama readiness, RCA/self-healing foundation, logs and reports.

## Module 2 MCP-assisted RCA update

This build includes Microsoft Playwright MCP assist for existing-framework RCA/self-healing. Use **Prepare Playwright MCP assist** before execution, then use **Check failed element with Playwright MCP** after a failed run. Playwright Test remains the deterministic runner; MCP is used to enrich locator/actionability diagnosis and AI repair prompts.


## Latest fix: Real browser launch for existing framework

Module 2 now discovers the actual Playwright root and executes all existing specs under `tests/**/*.spec.ts` / `tests/**/*.test.ts`. The GUI offers both `Visible browser / headed mode` and `Background / headless mode`. Default project is `Auto / use framework default` to avoid silently using a non-existing `chromium` project in client frameworks. See `docs/REAL_BROWSER_LAUNCH_AND_SPEC_DISCOVERY_FIX.md`.

## Latest fix: real external Playwright execution

Use the flow:
1. Existing Framework → paste external framework root.
2. Choose Visible browser / headed mode or Background / headless mode.
3. Click Learn this framework with AI.
4. Click Show tests selected for execution.
5. Click Run all selected existing tests.

The system now writes a real command launcher and console log inside the external framework under `reports/existing-framework/` so failures cannot be hidden by the GUI progress bar.

## Latest Pipeline Fix: RCA -> Safe Fix -> Failed-Only Rerun

This build fixes the post-execution agentic handoff for existing framework mode:

1. Failed-test inventory is recovered from `failed-tests.json`, `execution-report.json`, or `self-healing-report.json` so failed-only rerun does not silently skip.
2. `Create safe fix plan` now writes a reviewable self-healing report and clearly states that no files were changed.
3. `Fix failed tests safely` now reports success only when files actually changed and passed policy/confidence checks. If no files changed, the GUI shows a warning instead of a false success.
4. `Run failed tests again` always uses the same real Playwright runner that launched the browser during the first execution and targets only the original failed specs.
5. Custom commands are ignored for failed-only rerun unless they contain `{targets}`. This prevents accidental full-suite or no-op reruns.

Recommended flow:

1. Run all selected existing tests.
2. Explain failed tests.
3. Check failed element with Playwright MCP.
4. Create safe fix plan.
5. Fresh AI login if Codex patching is required.
6. Fix failed tests safely.
7. Confirm `changed_files` is not empty.
8. Run failed tests again.
9. Open consolidated report and self-healing report.

## Latest enhancement: choose specific existing test scripts

Module 2 now supports user-controlled execution selection from the existing Playwright framework.

1. Open **Existing Framework** and paste the framework root.
2. Click **Learn this framework with AI**.
3. Open **Run & Fix Tests**.
4. Optionally enter a module/folder filter such as `tests/specs/login`.
5. Click **Find scripts in framework**.
6. Tick only the scripts to execute.
7. Click **Run chosen tests**.

This does not remove the existing full-suite run, headed/headless choice, MCP-assisted RCA, self-healing, failed-only rerun, reports, runtime logs, or AI memory.

See `docs/VM_VDI_HORIZON_OMNISSA_SETUP_AND_TEST_SELECTION_GUIDE.md` for VM/VDI setup guidance.

## Safe Fix Scope Resolver enhancement

This build improves the self-healing file-scope resolver used by **Fix failed tests safely**. It can now resolve failed specs and related POM/helper files from absolute Windows paths, partial filenames, `tests/specs/**/*.specs.ts`, tsconfig aliases, and common enterprise Playwright folders. See `docs/SAFE_FIX_SCOPE_RESOLVER_FIX.md`.

## Hotfix included: failed-only rerun archive 500

This build fixes a Windows error where **Run failed tests again** could fail before execution with `shutil.Error / WinError 3` while archiving the previous Playwright HTML report. Report archiving is now best-effort and will not block failed-only rerun.

See `docs/FAILED_ONLY_RERUN_ARCHIVE_500_FIX.md`.

## New in this build: Agentic Multi-Agent Framework Understanding

Module 2 now performs deeper framework learning before RCA/self-healing. Click **Deep learn this framework with AI** to create architecture maps, spec→page→pageObject dependency chains, locator strategy analysis, AUT flow hints, safe patch scope memory, and human-readable framework understanding report.

Open report:
`generated-playwright/reports/existing-framework/agentic-framework-understanding.html`

See:
`docs/AGENTIC_MULTI_AGENT_FRAMEWORK_UNDERSTANDING_GUIDE.md`

## Human intervention and combined report enhancement

This build includes a human-in-the-loop memory workflow under **Run & Fix Tests**. When AI cannot safely patch framework/environment/test-data/AUT issues, use **Show what human input is needed**, then save your clarification using **Save human update to AI memory**. The next RCA/self-healing action will use this memory.

After failed-only rerun, open **Logs & Reports -> Open combined first-run + rerun report** to see the original execution plus the failed-only rerun in one report.

## AI Fix Apply with Rollback enhancement

This build keeps AI fixes for validation when they are within the failed-test scope, lists impacted files, and provides a `Rollback last AI fix` button. Use the Human Intervention section to approve additional framework files for AI patching when the automatic safe scope is too narrow.

## Update: AI Fix Permission Modes

This build adds a practical AI fix mode for local PC and VM/VDI workspaces:

- **Approved local/VM workspace**: default. The AI applies the patch, records changed files, keeps backup, and lets you validate using failed-only rerun. Use **Rollback last AI fix** if validation is bad.
- **VM/VDI approved workspace**: same behavior for Horizon/VDI execution workspaces.
- **Strict enterprise**: rolls back aggressively when strict guardrails detect severe violations.

The default approved mode avoids repeated rollback for normal locator, page method, helper, fixture, or spec-flow changes. It still blocks destructive test-disabling patterns such as `test.skip`, `test.fixme`, and `.only`.


## Runtime Human Approval Popup for AI Fixes

This build adds a runtime approval popup before AI applies a fix. When **Fix failed tests safely** is clicked, the GUI shows failed scope, safe files, risks, best-practice recommendations and lets the user **Approve & Apply**, **Deny**, or provide guidance. Approved guidance is saved into project AI memory and used by Codex/Ollama during patching. See `docs/RUNTIME_HUMAN_APPROVAL_POPUP_GUIDE.md`.

## Distributed report location correction

When using an existing Playwright framework outside this AI/RAG repo, the primary distributed execution report is saved in the framework itself:

```text
<existing-playwright-framework>/.aiqa-history/reports/distributed-execution-report.html
```

The AI solution also writes a central GUI mirror under:

```text
generated-playwright/reports/existing-framework/distributed-execution-report.html
```

The framework-local report is the source of truth; the central mirror exists only for GUI convenience.

## Latest enhancement: Central-source worker execution model

For distributed VM execution, the preferred setup is now:

```text
Central VM = AI solution + GUI + Playwright framework source-of-truth + RAG/RCA/self-healing/reports
Worker VMs = lightweight runner agent + Node/Playwright browsers + AUT access
```

In the GUI, choose **Worker execution source = Central shared framework folder** and provide the UNC path that worker VMs can access, for example:

```text
\\10.20.5.10\AIQA_Frameworks\client-playwright-framework
```

The previous worker-local framework mode still exists for compatibility.
See `docs/CENTRAL_SOURCE_WORKER_EXECUTION_ARCHITECTURE.md`.

## Enhancement: Central VM / Worker VM execution target modes

This build adds explicit execution target modes in **Run & Fix Tests → Distributed node-hub execution**:

```text
1. Central VM only
2. Central VM + worker VMs
3. Worker VMs only
```

Use **Central VM only** when VM-1 should run all tests itself. Use **Central VM + worker VMs** when VM-1 should also act as a worker along with worker VMs. Use **Worker VMs only** when VM-1 should only coordinate and should not run tests.

Example hybrid allocation:

```text
Central-VM-Worker=25
10.20.5.31=25
10.20.5.32=25
10.20.5.33=25
```

Detailed guide:

```text
docs/CENTRAL_AND_WORKER_EXECUTION_MODES.md
```


## GUI startup syntax hotfix

This build fixes a Windows/VM GUI startup failure caused by a Python f-string backslash expression in `qa_pipeline/agents/existing_framework_control/controller.py`. The GUI app import was validated after the fix. See `docs/GUI_STARTUP_SYNTAX_HOTFIX.md`.


## GUI URL correction for VM mode

If the console shows `Uvicorn running on http://0.0.0.0:8080`, do not open `http://0.0.0.0:8080` in the browser. `0.0.0.0` is only the server bind address.

Use:

```text
Same VM: http://127.0.0.1:8080
Other VM/VDI: http://<Central-VM-IP>:8080
```

If `127.0.0.1:8080` works but another VM/VDI cannot open the GUI, allow inbound TCP 8080 on the Central VM firewall. See `docs/GUI_STARTUP_URL_AND_FIREWALL_GUIDE.md`.


## AstraHeal AI branding update

The visible GUI name is now **AstraHeal AI — Multi-Agent Playwright Automation Studio** instead of Module 2.

Open the branded GUI URL:

```text
http://127.0.0.1:8080/astraheal-ai
```

From another VM/VDI, use:

```text
http://<Central-VM-IP>:8080/astraheal-ai
```

The old root URL and `/api/module2/...` routes remain supported for backward compatibility. The GUI uses the branded `/api/astraheal/...` alias. See `docs/ASTRAHEAL_AI_BRANDING_AND_URL_GUIDE.md`.

---

## AstraHeal AI heavy-lifting balance update

This build adds a dedicated AI heavy-lifting plan for Central VM + worker VM execution.

Recommended mode:

```text
Central VM = AI brain, RAG memory, framework source-of-truth, RCA, self-healing, Codex patching, reports
Worker VMs = browser/test execution + Playwright MCP/DOM evidence collection
```

New GUI area:

```text
Run & Fix Tests -> 2C. AI heavy-lifting balance for Codex / MCP / OpenAI / DeepSeek
```

Use:

```text
AI heavy-lifting mode = Central brain + worker MCP/browser evidence
Worker AI role = Browser + Playwright MCP evidence only
DOM crawl mode = Worker MCP when AUT is reachable only on worker
Codex patch location = Central VM source-of-truth only
```

New report:

```text
<existing-framework>/.aiqa-history/reports/ai-heavy-lifting-plan.html
```

See:

```text
docs/AI_HEAVY_LIFTING_BALANCE_CODEX_MCP_VM_WORKERS.md
configs/ai-heavy-lifting-policy.example.json
```

## VM GUI startup hotfix — Python 3.11 f-string compatibility

This build includes an additional VM startup fix for Python 3.11 environments. Some generated Java/API framework helper code used Python f-string expressions containing escaped quotes/backslashes. Newer Python versions tolerated this, but Python 3.11 rejects it during FastAPI import with:

```text
SyntaxError: f-string expression part cannot include a backslash
```

Fixed areas:

- `qa_pipeline/agents/api_framework_control/controller.py`
- `qa_pipeline/core/vdi_agent_control.py`
- `qa_pipeline/core/distributed_history.py`
- `qa_pipeline/core/agentic_nodehub.py`

Validation performed:

```powershell
python -W error::SyntaxWarning -m compileall -q qa_pipeline
python -c "import qa_pipeline.gui.app as app; print('APP_IMPORT_OK')"
```

Open AstraHeal AI on the same VM at:

```text
http://127.0.0.1:8080/astraheal-ai
```

From another VM/VDI, open:

```text
http://<Central-VM-IP>:8080/astraheal-ai
```

## Windows VM lxml / python-docx install fix

If pip fails while installing `lxml` under `.venv\Lib\site-packages\lxml\isoschematron...`, the cause is usually a long Windows extraction path. This build automatically creates the virtual environment in a short user-writable path when needed:

```text
%USERPROFILE%\.aiqa\venvs\astraheal-<hash>
```

You can override it with:

```powershell
setx AIQA_VENV_DIR "C:\AIQA_VENVS\astraheal-main"
```

See `docs/WINDOWS_LXML_LONG_PATH_INSTALL_FIX.md`.

## New in this build: MCP readiness preflight + AI build fix

Before Microsoft Playwright MCP assist starts, AstraHeal AI now performs a readiness preflight on the selected existing framework:

1. Checks the framework path and `package.json`.
2. Runs `npm run build` if the framework has a `build` script.
3. Runs `npx playwright test --list` to verify test discovery.
4. Checks Playwright browser command readiness.
5. If TypeScript/build errors are found, the GUI stops the spinner and asks the user to choose:
   - Fix with Codex
   - Continue MCP without build
   - Cancel

Reports are saved under the framework source-of-truth folder:

```text
<framework>/.aiqa-history/reports/mcp-readiness-preflight.html
<framework>/.aiqa-history/reports/mcp-readiness-preflight.json
```

This avoids the old behavior where MCP preparation could appear stuck while the framework had TypeScript compile errors.

## VM startup validation

Before launching on a Central VM, you can verify that the GUI imports cleanly:

```powershell
python scripts\validate_vm_startup.py
```

Expected result:

```text
VM_STARTUP_VALIDATION_OK
```

If it fails, use the file/line shown in the validation error. This catches Python 3.11+ import-time issues before Uvicorn starts.
