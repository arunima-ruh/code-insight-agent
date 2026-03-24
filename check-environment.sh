#!/bin/bash
set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "🔍 Code Insight Agent — Environment Check"
echo "=========================================="
echo ""

ERRORS=0
WARNINGS=0

# Check for required binaries
echo "📦 Checking required binaries..."
for bin in curl jq python3; do
  if command -v $bin &> /dev/null; then
    echo -e "${GREEN}✓${NC} $bin found"
  else
    echo -e "${RED}✗${NC} $bin not found"
    ERRORS=$((ERRORS + 1))
  fi
done
echo ""

# Load .env if it exists
if [ -f .env ]; then
  echo "📄 Loading .env file..."
  export $(cat .env | grep -v '^#' | xargs)
  echo -e "${GREEN}✓${NC} .env loaded"
else
  echo -e "${YELLOW}⚠${NC} .env not found (using environment variables)"
  WARNINGS=$((WARNINGS + 1))
fi
echo ""

# Check required environment variables
echo "🔑 Checking required environment variables..."
for var in DATA_INGESTION_BASE_URL DATA_INGESTION_ORG_ID DATA_INGESTION_AGENT_ID; do
  if [ -z "${!var:-}" ]; then
    echo -e "${RED}✗${NC} $var not set"
    ERRORS=$((ERRORS + 1))
  else
    echo -e "${GREEN}✓${NC} $var set"
  fi
done
echo ""

# Test data ingestion service connectivity
if [ -n "${DATA_INGESTION_BASE_URL:-}" ]; then
  echo "🌐 Testing data ingestion service connectivity..."
  if curl -s -f -m 10 "${DATA_INGESTION_BASE_URL}/health" > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Data ingestion service reachable"
  else
    echo -e "${YELLOW}⚠${NC} Data ingestion service unreachable (may be cold starting)"
    WARNINGS=$((WARNINGS + 1))
  fi
  echo ""
fi

# Summary
echo "=========================================="
if [ $ERRORS -eq 0 ]; then
  echo -e "${GREEN}✓ Environment check passed${NC}"
  if [ $WARNINGS -gt 0 ]; then
    echo -e "${YELLOW}⚠ $WARNINGS warning(s)${NC}"
  fi
  exit 0
else
  echo -e "${RED}✗ Environment check failed with $ERRORS error(s)${NC}"
  exit 1
fi
