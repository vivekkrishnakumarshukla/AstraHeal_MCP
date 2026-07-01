param(
  [ValidateSet('codex','ollama','deterministic')][string]$Provider = 'codex',
  [string]$Model = 'llama3'
)
$baseUrl = 'https://www.acima.com/en'
python -m qa_pipeline.cli run-e2e --source samples\srs\acima_requirements.txt --source-type srs --feature acima --base-url $baseUrl --provider $Provider --model $Model --skip-npm
Write-Host 'Now open generated-playwright/tests/generated/acima.spec.ts and generated-playwright/pages/AcimaPage.ts' -ForegroundColor Green
