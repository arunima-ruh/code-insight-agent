---
name: code-explanation-generator
version: 1.0.0
description: "Analyzes code, detects language, generates high-level overview + key concepts explanation"
user-invocable: false
metadata:
  openclaw:
    requires:
      bins: [python3]
      env: []
    native_tool: exec
---

# Code Explanation Generator

Analyzes code and generates educational explanations with overview and key concepts.

## Language Detection

Detects programming language from file extension:

```bash
#!/bin/bash
FILENAME="main.c"

case "$FILENAME" in
  *.py) LANGUAGE="Python" ;;
  *.js) LANGUAGE="JavaScript" ;;
  *.ts) LANGUAGE="TypeScript" ;;
  *.java) LANGUAGE="Java" ;;
  *.go) LANGUAGE="Go" ;;
  *.rs) LANGUAGE="Rust" ;;
  *.c) LANGUAGE="C" ;;
  *.cpp|*.cc|*.cxx) LANGUAGE="C++" ;;
  *.cs) LANGUAGE="C#" ;;
  *.rb) LANGUAGE="Ruby" ;;
  *.php) LANGUAGE="PHP" ;;
  *.swift) LANGUAGE="Swift" ;;
  *.kt) LANGUAGE="Kotlin" ;;
  *.sh|*.bash) LANGUAGE="Bash" ;;
  *.sql) LANGUAGE="SQL" ;;
  *.html) LANGUAGE="HTML" ;;
  *.css) LANGUAGE="CSS" ;;
  *.json) LANGUAGE="JSON" ;;
  *.yaml|*.yml) LANGUAGE="YAML" ;;
  *.xml) LANGUAGE="XML" ;;
  *) LANGUAGE="Unknown" ;;
esac

echo "Detected language: $LANGUAGE"
```

## Generate Explanation

Uses Python to analyze code structure and generate explanation:

```python
#!/usr/bin/env python3
import sys
import json

# Read code content from stdin
code_content = sys.stdin.read()
filename = sys.argv[1] if len(sys.argv) > 1 else "unknown"
language = sys.argv[2] if len(sys.argv) > 2 else "Unknown"

# Count lines
line_count = len(code_content.split('\n'))

# Analyze code (simplified — in production, use LLM)
# For now, generate a basic overview
overview = f"This is a {language} file with {line_count} lines of code."

# Detect key concepts based on language
key_concepts = []
if language == "Python":
    if "def " in code_content:
        key_concepts.append("Functions: Uses function definitions")
    if "class " in code_content:
        key_concepts.append("Classes: Object-oriented design")
    if "import " in code_content:
        key_concepts.append("Modules: External dependencies")
elif language == "JavaScript":
    if "function " in code_content or "=>" in code_content:
        key_concepts.append("Functions: Uses function definitions")
    if "class " in code_content:
        key_concepts.append("Classes: Object-oriented design")
    if "async " in code_content or "await " in code_content:
        key_concepts.append("Async: Asynchronous operations")
elif language == "Java":
    if "class " in code_content:
        key_concepts.append("Classes: Object-oriented design")
    if "interface " in code_content:
        key_concepts.append("Interfaces: Abstraction patterns")
    if "public static void main" in code_content:
        key_concepts.append("Entry point: Main method")
elif language == "C":
    if "#include" in code_content:
        key_concepts.append("Headers: External dependencies")
    if "struct " in code_content:
        key_concepts.append("Structures: Data organization")
    if "int main(" in code_content:
        key_concepts.append("Entry point: Main function")

# Format output
explanation = {
    "language": language,
    "line_count": line_count,
    "overview": overview,
    "key_concepts": key_concepts if key_concepts else ["General code structure"]
}

print(json.dumps(explanation, indent=2))
```

## Full Pipeline

```bash
#!/bin/bash

# Input: code content from previous skill
CODE_CONTENT="$1"
FILENAME="$2"
GITHUB_URL="$3"

# Detect language
case "$FILENAME" in
  *.py) LANGUAGE="Python" ;;
  *.js) LANGUAGE="JavaScript" ;;
  *.c) LANGUAGE="C" ;;
  *) LANGUAGE="Unknown" ;;
esac

# Generate explanation
EXPLANATION=$(echo "$CODE_CONTENT" | python3 -c '
import sys, json
code = sys.stdin.read()
line_count = len(code.split("\n"))
language = "'"$LANGUAGE"'"

explanation = {
  "overview": f"This {language} file contains {line_count} lines of code.",
  "key_concepts": ["Concept 1", "Concept 2", "Concept 3"],
  "language": language,
  "line_count": line_count
}
print(json.dumps(explanation))
')

echo "$EXPLANATION"
```

## Output Format

```json
{
  "language": "Python",
  "line_count": 150,
  "overview": "This is a Python file with 150 lines of code.",
  "key_concepts": [
    "Functions: Uses function definitions",
    "Classes: Object-oriented design",
    "Modules: External dependencies"
  ]
}
```

## Markdown Formatting

Convert JSON explanation to markdown:

```bash
#!/bin/bash
EXPLANATION_JSON='{"language":"Python","line_count":150,"overview":"...","key_concepts":[...]}'

echo "## Code Overview"
echo ""
echo "$EXPLANATION_JSON" | jq -r '.overview'
echo ""
echo "## Key Concepts"
echo ""
echo "$EXPLANATION_JSON" | jq -r '.key_concepts[]' | while read concept; do
  echo "- $concept"
done
```

## Integration with LLM (Advanced)

For production use, replace the basic analysis with an LLM call:

```bash
#!/bin/bash
CODE_CONTENT="$1"
LANGUAGE="$2"

# Call LLM via exec
PROMPT="Analyze this $LANGUAGE code and provide:\n1. High-level overview\n2. Key concepts\n\nCode:\n$CODE_CONTENT"

# Example: use OpenClaw's LLM integration
# EXPLANATION=$(openclaw llm --prompt "$PROMPT")
```

## Notes

- Basic implementation uses pattern matching
- Production version should use LLM for deep analysis
- Supports 20+ programming languages
- Explanations are educational, not exhaustive
