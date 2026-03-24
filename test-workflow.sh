#!/bin/bash
set -euo pipefail

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "🧪 Code Insight Agent — Workflow Test"
echo "======================================"
echo ""

# Check for GitHub URL argument
if [ $# -eq 0 ]; then
  echo "Usage: ./test-workflow.sh <github-url>"
  echo "Example: ./test-workflow.sh https://github.com/torvalds/linux/blob/master/init/main.c"
  exit 1
fi

GITHUB_URL=$1
export RUN_ID="test-$(date +%s)"

# Load .env
if [ -f .env ]; then
  export $(cat .env | grep -v '^#' | xargs)
fi

echo "🔗 GitHub URL: $GITHUB_URL"
echo "🆔 Run ID: $RUN_ID"
echo ""

# Step 1: Convert GitHub URL to raw URL
echo "Step 1: Converting to raw URL..."
RAW_URL=$(echo "$GITHUB_URL" | sed -e 's|github.com|raw.githubusercontent.com|' -e 's|/blob/|/|')
echo -e "${GREEN}✓${NC} Raw URL: $RAW_URL"
echo ""

# Step 2: Fetch code content
echo "Step 2: Fetching code content..."
CODE_CONTENT=$(curl -s -f "$RAW_URL" || echo "")
if [ -z "$CODE_CONTENT" ]; then
  echo "❌ Failed to fetch code content"
  exit 1
fi
LINE_COUNT=$(echo "$CODE_CONTENT" | wc -l | xargs)
echo -e "${GREEN}✓${NC} Fetched $LINE_COUNT lines of code"
echo ""

# Step 3: Detect language
echo "Step 3: Detecting language..."
FILENAME=$(basename "$GITHUB_URL")
case "$FILENAME" in
  *.py) LANGUAGE="Python" ;;
  *.js) LANGUAGE="JavaScript" ;;
  *.ts) LANGUAGE="TypeScript" ;;
  *.java) LANGUAGE="Java" ;;
  *.go) LANGUAGE="Go" ;;
  *.rs) LANGUAGE="Rust" ;;
  *.c) LANGUAGE="C" ;;
  *.cpp|*.cc) LANGUAGE="C++" ;;
  *.cs) LANGUAGE="C#" ;;
  *.rb) LANGUAGE="Ruby" ;;
  *.php) LANGUAGE="PHP" ;;
  *.swift) LANGUAGE="Swift" ;;
  *.kt) LANGUAGE="Kotlin" ;;
  *) LANGUAGE="Unknown" ;;
esac
echo -e "${GREEN}✓${NC} Detected language: $LANGUAGE"
echo ""

# Step 4: Generate explanation (mock for test)
echo "Step 4: Generating explanation..."
EXPLANATION="## Code Overview\n\nThis is a $LANGUAGE file with $LINE_COUNT lines of code.\n\n## Key Concepts\n\n- File: $FILENAME\n- Language: $LANGUAGE\n- Lines: $LINE_COUNT"
echo -e "${GREEN}✓${NC} Explanation generated"
echo ""

# Step 5: Write metrics to data-ingestion
echo "Step 5: Writing metrics..."
METRICS_PAYLOAD=$(cat <<EOF
{
  "run_id": "$RUN_ID",
  "agent_id": "$DATA_INGESTION_AGENT_ID",
  "metrics": [
    {
      "metric_name": "explanation_generated",
      "metric_value": 1,
      "run_id": "$RUN_ID"
    },
    {
      "metric_name": "code_lines_analyzed",
      "metric_value": $LINE_COUNT,
      "run_id": "$RUN_ID"
    }
  ]
}
EOF
)

METRICS_RESPONSE=$(curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/metrics" \
  -H "Content-Type: application/json" \
  -d "$METRICS_PAYLOAD" || echo '{"success":false}')

if echo "$METRICS_RESPONSE" | jq -e '.success' > /dev/null 2>&1; then
  echo -e "${GREEN}✓${NC} Metrics written successfully"
else
  echo -e "${YELLOW}⚠${NC} Metrics write failed (may be cold start)"
fi
echo ""

# Step 6: Write narratives
echo "Step 6: Writing narratives..."
NARRATIVES_PAYLOAD=$(cat <<EOF
{
  "run_id": "$RUN_ID",
  "agent_id": "$DATA_INGESTION_AGENT_ID",
  "narratives": [
    {
      "narrative_type": "github_url",
      "narrative_text": "$GITHUB_URL",
      "run_id": "$RUN_ID"
    },
    {
      "narrative_type": "language_detected",
      "narrative_text": "$LANGUAGE",
      "run_id": "$RUN_ID"
    }
  ]
}
EOF
)

NARRATIVES_RESPONSE=$(curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/narratives" \
  -H "Content-Type: application/json" \
  -d "$NARRATIVES_PAYLOAD" || echo '{"success":false}')

if echo "$NARRATIVES_RESPONSE" | jq -e '.success' > /dev/null 2>&1; then
  echo -e "${GREEN}✓${NC} Narratives written successfully"
else
  echo -e "${YELLOW}⚠${NC} Narratives write failed (may be cold start)"
fi
echo ""

# Step 7: Display explanation
echo "Step 7: Generated explanation:"
echo "======================================"
echo -e "$EXPLANATION"
echo "======================================"
echo ""

echo -e "${GREEN}✅ Workflow test complete${NC}"
echo ""
echo "Note: Telegram delivery is not tested (requires message() tool in OpenClaw runtime)"
