$ErrorActionPreference = "Stop"
python -m qa_pipeline.cli run-e2e --source samples\jira\login_epic.json --source-type jira --feature login @args
