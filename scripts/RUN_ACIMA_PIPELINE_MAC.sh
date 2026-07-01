#!/usr/bin/env bash
set -euo pipefail
PROVIDER="${1:-codex}"
MODEL="${2:-llama3}"
BASE_URL='https://www.acima.com/en'
python -m qa_pipeline.cli run-e2e --source samples/srs/acima_requirements.txt --source-type srs --feature acima --base-url "$BASE_URL" --provider "$PROVIDER" --model "$MODEL" --skip-npm
echo 'Now open generated-playwright/tests/generated/acima.spec.ts and generated-playwright/pages/AcimaPage.ts'
