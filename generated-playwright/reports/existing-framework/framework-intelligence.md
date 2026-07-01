# Existing Playwright Framework Intelligence

- Framework path: `/mnt/data/fake_framework_dist`
- Generated at: `2026-06-30T05:58:56`
- Spec count: **7**
- POM grade: **strong** (100/100)

## Important mode decision
This mode bypasses requirement parsing, functional testcase generation, and generated Playwright script generation. It executes the provided framework in-place and uses failed-only RCA/self-healing when failures occur.

## Discovered scripts
```json
{
  "test": "playwright test"
}
```

## Directory model
```json
{
  "spec_dirs": [
    "tests",
    "tests/ai-generated",
    "tests/specs",
    "tests/specs/login",
    "tests/specs/search"
  ],
  "page_dirs": [
    "pages"
  ],
  "page_object_dirs": [
    "pageObjects"
  ],
  "fixture_dirs": [],
  "test_data_dirs": [],
  "utility_dirs": [
    "utils"
  ]
}
```

## Strict rules
- Bypass Requirement/Input/Testcase/Generated Playwright phases for this mode.
- Do not copy or overwrite the user's framework into generated-playwright.
- Execute the framework in-place from the provided folder.
- RCA and self-healing must use failed-tests inventory only.
- Patch failed specs and their imported page/pageObject/helper files only.
- Prefer PageObjects first, then page methods/BasePage/helpers; avoid raw locator fixes inside specs.
- Robust RCA uses five signals before patching: DOM diff, trace timing, HAR diff, fixture/seed diff, and cross-run flakiness frequency.
- Assertion updates are blocked unless the assertion drift classifier marks the change as cosmetic and above semantic threshold.

## Framework Intelligence V2
- HTML: `generated-playwright/reports/existing-framework/framework-intelligence-v2.html`
- RAG chunks indexed: **13**
- Coverage: architecture, technology stack, trigger flows, normal flows, backend/API/DB hints, test data validation, VDI/VM/VPN hints.
