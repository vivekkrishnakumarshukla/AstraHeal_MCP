

## Dynamic website / Acima SRS build

This version includes a dynamic web profile for the uploaded Acima-style requirements. Start Docker and the AI provider before running the pipeline. See:

```text
docs/ACIMA_DYNAMIC_WEB_ALIGNMENT_GUIDE.md
```

Quick CLI run:

```bash
python -m qa_pipeline.cli run-e2e --source samples/srs/acima_requirements.txt --source-type srs --feature acima --base-url https://www.acima.com/en --provider codex --skip-npm
```

# Agentic AI QA Automation Pipeline - Windows/Mac GUI + Playwright-MCP Build

This is a management-demo-friendly and developer-ready enterprise starter repo for AI-powered QA automation.

The product flow is simple:

```text
User requirement / Jira / SRS / PDF / DOCX
        ↓
Python parser + AI provider: Codex CLI or Ollama Llama3
        ↓
Functional testcase JSON under testcases/
        ↓
Reuse-aware Python generator scans generated-playwright/
        ↓
TypeScript Playwright files under generated-playwright/
        ↓
Static review + Playwright execution + Playwright-MCP readiness
```

## Folder rules

```text
qa_pipeline/                 Python GUI, RAG, parsers, phase agents, AI provider wrappers

generated-playwright/         All Playwright TypeScript framework files only
  pageObjects/                Locator definitions
  pages/                      Page classes and reusable methods
  tests/generated/            Generated specs
  fixtures/                   Playwright fixtures
  testData/                   Test data
  reports/                    Review/execution/reuse reports

testcases/                    Generated functional testcases first
  jira_epics/
  srs/
  pdf_docs/
  confluence/
  test_management/

infra/docker/                 Docker Compose stack for enterprise support services
mcp/                          Playwright-MCP config output
.vscode/                      MCP config for supported IDEs
```

## Version compatibility

Recommended:

- Python: 3.12.x preferred, 3.11.x also supported.
- Node.js: 20 LTS or 22 LTS.
- npm/npx: comes with Node.js.
- Playwright: installed inside `generated-playwright/`.
- Codex CLI: optional AI provider, configured by local `codex login` session.
- Ollama: optional local AI provider, use `llama3` or another installed local model.
- Docker Desktop: optional for simple GUI demo, recommended for full enterprise stack.

Avoid running from Anaconda base for demos when possible. Use the project `.venv` created by the install script.

## Windows setup

```powershell
cd C:\Users\vivek\OneDrive\Desktop
Expand-Archive .\AdvancedAIAutomation_GUI_AI_MCP_Enterprise_Build_v7.zip -DestinationPath .\AI_QA_MCP_Build -Force
cd .\AI_QA_MCP_Build

Set-ExecutionPolicy -Scope Process Bypass
.\INSTALL_WINDOWS.ps1
.\START_GUI_WINDOWS.ps1
```

Open:

```text
http://127.0.0.1:8080
```

## Mac setup

```bash
unzip AdvancedAIAutomation_GUI_AI_MCP_Enterprise_Build_v7.zip -d AI_QA_MCP_Build
cd AI_QA_MCP_Build

chmod +x INSTALL_MAC.sh START_GUI_MAC.sh scripts/*.sh
./INSTALL_MAC.sh
./START_GUI_MAC.sh
```

Open:

```text
http://127.0.0.1:8080
```

## Configure Codex CLI

Do not store ChatGPT username/password or OpenAI keys in `.env`.

Run one of these in terminal:

```bash
codex login
```

For restricted VDI/laptop:

```bash
codex login --device-auth
```

Then open GUI -> Codex / Ollama -> Check Codex/Ollama.

## Configure Ollama Llama3

```bash
ollama pull llama3
ollama serve
```

Then select provider = Ollama in the GUI.

## Docker Compose

Docker is not mandatory for the small local GUI demo, but it is recommended for enterprise mode because it starts supporting services consistently on Windows/Mac/VDI/CI.

Start core services:

```bash
docker compose -f infra/docker/docker-compose.yml up -d redis postgres qdrant minio
```

Start with Ollama container:

```bash
docker compose -f infra/docker/docker-compose.yml --profile ollama up -d redis postgres qdrant minio ollama
```

Start GUI through Docker:

```bash
docker compose -f infra/docker/docker-compose.yml --profile app up --build pipeline-gui
```

## GUI step-by-step flow

1. Dashboard -> Verify prerequisites.
2. Project Setup -> enter application URL, feature name, source type, provider.
3. Project Setup -> click Load required website/application.
4. Codex / Ollama -> check selected AI provider.
5. Requirement Input -> paste/upload requirement.
6. Requirement Input -> Generate functional testcases.
7. Functional Testcases -> review testcase JSON.
8. Generated Playwright -> Generate reusable Playwright.
9. Reports -> review generated spec/page/pageObjects/reuse report.
10. Generated Playwright -> Static review.
11. Playwright MCP -> Check Playwright MCP.
12. Generated Playwright -> Execute generated test.

## CLI equivalent

```bash
python -m qa_pipeline.cli doctor
python -m qa_pipeline.cli serve-gui --host 127.0.0.1 --port 8080
```

Manual testcase generation:

```bash
python -m qa_pipeline.cli generate-testcases --source samples/jira/login_epic.json --source-type jira --feature login
python -m qa_pipeline.cli generate --source-type jira --feature login --provider codex
python -m qa_pipeline.cli review --skip-npm
python -m qa_pipeline.cli execute --feature login --project chromium
```

## Why AI + deterministic guardrails both exist

Codex/Ollama can understand requirements and assist generation. However, automation repositories need deterministic safety rules:

- never generate isolated scripts;
- always scan existing locators and methods first;
- never inline locators in spec files;
- always place Playwright code under `generated-playwright/`;
- always produce traceable functional testcase JSON first.

Therefore this repo uses AI for planning and assistance, then deterministic guardrails for safe final code writing.

## v9 Windows UTF-8 Fix

This build fixes Windows Unicode encoding errors when uploaded SRS/PDF/DOCX text contains characters such as non-breaking hyphen, smart quotes, or bullets. Codex CLI subprocess calls now use UTF-8 and the GUI safely falls back to deterministic testcase generation instead of returning HTTP 500.

See: `docs/FIXED_V9_WINDOWS_UTF8_AI_PROVIDER.md`

## v11 dynamic web refinement

This build includes the v11 dynamic web fixes: URL guard against localhost/GUI URL leakage, full-page DOM crawl before Playwright generation, browser permission grants, large viewport, auto-scroll helpers, and improved reports. See `docs/V11_DYNAMIC_WEB_AI_CRAWL_FIXES.md`.


## v13 Agents & Phases coverage

This build adds a GUI page named **Agents & Phases**. It verifies the enterprise architecture agent matrix against the source code and shows which agents are working, stubbed, or planned. It does not change the existing v11 dynamic web crawl, functional testcase generation, reusable Playwright generation, MCP readiness, execution, or reporting behavior.

Backend endpoint:

```bash
curl http://127.0.0.1:8080/api/agents
```

Detailed verification guide: `docs/V12_AGENT_PHASE_COVERAGE_VERIFICATION.md`.


## v13 Root Cause and Self-Healing

This build adds guarded Phase 5 RCA and Self-Healing agents. See `docs/V13_ROOT_CAUSE_SELF_HEALING_GUIDE.md`.

Use GUI menu **RCA & Self-Healing** after a failed Playwright run. The agent analyzes failure artifacts, proposes fixes, backs up files, applies only strict-safe patches, and refreshes the enterprise HTML report.

## Page-source-aware dynamic website support

For modern websites, upload the SRS plus an optional page-source/DOM text file in the GUI. The Page Source Analyzer extracts headings, aria-labels, hrefs, links, buttons, and visible text. The generator uses this evidence before guessing locators, so examples like `Shop with Acima Leasing`, `Shop In-store`, and `Shop Online` generate stable Playwright locators from the real HTML source.

No command changes are required. The normal setup remains:

```powershell
python -m pip install -r requirements.txt
python -m pip install -e .
cd generated-playwright
npm config set registry https://registry.npmjs.org/
npm install --registry=https://registry.npmjs.org/
npx playwright install chromium
npm run build
cd ..
.\START_GUI_WINDOWS.ps1
```


## GUI Docker + Codex readiness fix

This build adds a GUI-managed, non-blocking AI provider connection flow and a more robust mandatory Docker readiness gate. Use the GUI to start Docker stack and connect Codex/Ollama. Docker Desktop must be running first.

See `docs/GUI_DOCKER_CODEX_READINESS_FIX.md`.

## Latest fix: location permission testcase generation

This build includes a generation guardrail for Jira/SRS lines such as `handle the location permission by browser`.
The parser now treats that phrase as a Playwright browser/context action instead of visible UI text. It generates `handle_location_permission` and `verify_store_list_populated` actions, and the generated Playwright code uses `handleLocationPermissionIfRequested()` plus `verifyStoreListPopulated()` inherited from `BasePage`.

Configure ZIP fallback for store-finder flows with:

```env
TEST_ZIP_CODE=84101
```

Details: `docs/LOCATION_PERMISSION_TESTCASE_AND_SELF_LEARNING_FIX.md`.


## Latest fix: Real browser launch for existing framework

Module 2 now discovers the actual Playwright root and executes all existing specs under `tests/**/*.spec.ts` / `tests/**/*.test.ts`. The GUI offers both `Visible browser / headed mode` and `Background / headless mode`. Default project is `Auto / use framework default` to avoid silently using a non-existing `chromium` project in client frameworks. See `docs/REAL_BROWSER_LAUNCH_AND_SPEC_DISCOVERY_FIX.md`.

### Agentic RCA/Self-Healing handoff fix

The existing-framework pipeline now treats "no files changed" as a warning/failure for the Apply Fix step. The failed-only rerun scope is preserved after proposal/apply, and rerun reads failed specs from the best available source: failed-tests inventory, execution report, or self-healing report. This prevents the GUI from showing a successful completion without an actual patch or rerun.


## Runtime Human Approval Popup for AI Fixes

This build adds a runtime approval popup before AI applies a fix. When **Fix failed tests safely** is clicked, the GUI shows failed scope, safe files, risks, best-practice recommendations and lets the user **Approve & Apply**, **Deny**, or provide guidance. Approved guidance is saved into project AI memory and used by Codex/Ollama during patching. See `docs/RUNTIME_HUMAN_APPROVAL_POPUP_GUIDE.md`.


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
