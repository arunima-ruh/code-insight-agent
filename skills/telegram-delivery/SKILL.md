---
name: telegram-delivery
version: 1.0.0
description: "Sends formatted code explanation to user's Telegram"
user-invocable: false
metadata:
  openclaw:
    requires:
      bins: []
      env: []
    native_tool: message
---

# Telegram Delivery

Sends formatted code explanations to Telegram using OpenClaw's native message() tool.

## Message Format

```markdown
💡 **Code Insight**

🔗 **URL:** https://github.com/user/repo/blob/main/file.py
🏷️ **Language:** Python
📊 **Lines:** 150

## Code Overview

This is a Python file that implements a REST API server using FastAPI...

## Key Concepts

- **REST API**: Uses FastAPI framework for HTTP endpoints
- **Database**: SQLAlchemy ORM for database operations
- **Async**: Asynchronous route handlers
```

## Usage in SOUL.md

The agent uses the `message()` tool to send explanations:

```python
# Pseudo-code for agent execution
message(
    action="send",
    channel="telegram",
    target="<user_telegram_id>",
    message=formatted_explanation
)
```

## Formatting Guidelines

1. **Use emojis** for visual hierarchy (💡 🔗 🏷️ 📊)
2. **Bold headers** for sections
3. **Code blocks** for code snippets
4. **Bullet points** for key concepts
5. **Keep it concise** — 3-5 paragraphs max

## Example Shell Implementation

For testing outside OpenClaw runtime:

```bash
#!/bin/bash

GITHUB_URL="$1"
LANGUAGE="$2"
LINE_COUNT="$3"
OVERVIEW="$4"
KEY_CONCEPTS="$5"

MESSAGE=$(cat <<EOF
💡 **Code Insight**

🔗 **URL:** $GITHUB_URL
🏷️ **Language:** $LANGUAGE
📊 **Lines:** $LINE_COUNT

## Code Overview

$OVERVIEW

## Key Concepts

$KEY_CONCEPTS
EOF
)

# In OpenClaw runtime, use:
# message(action="send", channel="telegram", target="...", message="$MESSAGE")

# For testing, just print:
echo "$MESSAGE"
```

## Error Handling

If message delivery fails:
- Log error to result_metrics (explanation_generated = 0)
- Retry once after 5 seconds
- Send fallback error message

## Notes

- Uses OpenClaw's pre-configured Telegram channel
- No API key required (uses runtime integration)
- Supports markdown formatting
- Respects Telegram message length limits (4096 chars)
