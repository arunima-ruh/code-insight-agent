#!/bin/bash
set -euo pipefail

echo "📦 Code Insight Agent — Dependency Installer"
echo "============================================="
echo ""

# Detect OS
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
  OS="linux"
elif [[ "$OSTYPE" == "darwin"* ]]; then
  OS="macos"
else
  echo "❌ Unsupported OS: $OSTYPE"
  exit 1
fi

echo "🖥️  Detected OS: $OS"
echo ""

# Install curl (usually pre-installed)
if ! command -v curl &> /dev/null; then
  echo "📦 Installing curl..."
  if [ "$OS" == "linux" ]; then
    sudo apt-get update && sudo apt-get install -y curl
  elif [ "$OS" == "macos" ]; then
    echo "curl should be pre-installed on macOS"
    exit 1
  fi
else
  echo "✓ curl already installed"
fi

# Install jq
if ! command -v jq &> /dev/null; then
  echo "📦 Installing jq..."
  if [ "$OS" == "linux" ]; then
    sudo apt-get update && sudo apt-get install -y jq
  elif [ "$OS" == "macos" ]; then
    brew install jq
  fi
else
  echo "✓ jq already installed"
fi

# Install Python 3
if ! command -v python3 &> /dev/null; then
  echo "📦 Installing python3..."
  if [ "$OS" == "linux" ]; then
    sudo apt-get update && sudo apt-get install -y python3
  elif [ "$OS" == "macos" ]; then
    brew install python3
  fi
else
  echo "✓ python3 already installed"
fi

echo ""
echo "✅ All dependencies installed"
echo ""
echo "Next steps:"
echo "1. Copy .env.example to .env and fill in your values"
echo "2. Run ./check-environment.sh to validate setup"
