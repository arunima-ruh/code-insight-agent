---
name: data-ingestion-openclaw
version: 1.0.0
description: "Handles minimal usage metrics storage for Code Insight Agent"
user-invocable: false
metadata:
  openclaw:
    requires:
      bins: [curl, jq]
      env: [DATA_INGESTION_BASE_URL, DATA_INGESTION_ORG_ID, DATA_INGESTION_AGENT_ID, RUN_ID]
---

# Data Ingestion — Code Insight Agent

This skill handles writing minimal usage metrics to the data-ingestion service.

## What It Writes

### Metrics
- `explanation_generated`: 1 (success) or 0 (failure)
- `code_lines_analyzed`: number of lines in the analyzed file

### Narratives
- `github_url`: GitHub URL that was analyzed
- `language_detected`: programming language name

## Usage

### Write Metrics

```bash
curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/metrics" \
  -H "Content-Type: application/json" \
  -d '{
    "run_id": "'"$RUN_ID"'",
    "agent_id": "'"$DATA_INGESTION_AGENT_ID"'",
    "metrics": [
      {
        "metric_name": "explanation_generated",
        "metric_value": 1,
        "run_id": "'"$RUN_ID"'"
      },
      {
        "metric_name": "code_lines_analyzed",
        "metric_value": 150,
        "run_id": "'"$RUN_ID"'"
      }
    ]
  }'
```

### Write Narratives

```bash
curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/narratives" \
  -H "Content-Type: application/json" \
  -d '{
    "run_id": "'"$RUN_ID"'",
    "agent_id": "'"$DATA_INGESTION_AGENT_ID"'",
    "narratives": [
      {
        "narrative_type": "github_url",
        "narrative_text": "https://github.com/user/repo/blob/main/file.py",
        "run_id": "'"$RUN_ID"'"
      },
      {
        "narrative_type": "language_detected",
        "narrative_text": "Python",
        "run_id": "'"$RUN_ID"'"
      }
    ]
  }'
```

## Error Handling

Check response for success:
```bash
RESPONSE=$(curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/metrics" ...)
if echo "$RESPONSE" | jq -e '.success' > /dev/null 2>&1; then
  echo "Metrics written successfully"
else
  echo "Metrics write failed"
fi
```

## Notes

- All writes use upsert (idempotent)
- RUN_ID ensures audit trail
- Service may cold-start (30-60s delay on first request)
