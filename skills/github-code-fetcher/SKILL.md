---
name: github-code-fetcher
version: 1.0.0
description: "Fetches raw code content from GitHub URLs (supports files, gists, raw URLs)"
user-invocable: false
metadata:
  openclaw:
    requires:
      bins: [curl]
      env: []
    native_tool: WebFetch
---

# GitHub Code Fetcher

Fetches raw code content from public GitHub URLs using the native WebFetch tool.

## Supported URL Formats

- Files: `https://github.com/user/repo/blob/branch/file.ext`
- Gists: `https://gist.github.com/user/id`
- Raw URLs: `https://raw.githubusercontent.com/user/repo/branch/file.ext`

## Usage

### Step 1: Convert GitHub URL to Raw URL

For regular GitHub files:
```bash
GITHUB_URL="https://github.com/torvalds/linux/blob/master/init/main.c"
RAW_URL=$(echo "$GITHUB_URL" | sed -e 's|github.com|raw.githubusercontent.com|' -e 's|/blob/|/|')
echo "Raw URL: $RAW_URL"
```

For gists:
```bash
GIST_URL="https://gist.github.com/user/abc123"
RAW_URL="${GIST_URL}/raw"
```

### Step 2: Fetch Code Content

```bash
CODE_CONTENT=$(curl -s -f "$RAW_URL")
if [ -z "$CODE_CONTENT" ]; then
  echo "Error: Failed to fetch code content"
  exit 1
fi
```

### Step 3: Count Lines

```bash
LINE_COUNT=$(echo "$CODE_CONTENT" | wc -l | xargs)
echo "Fetched $LINE_COUNT lines of code"
```

### Step 4: Save to Temp File (Optional)

```bash
echo "$CODE_CONTENT" > /tmp/code_content.txt
```

## Example

```bash
#!/bin/bash
GITHUB_URL="https://github.com/torvalds/linux/blob/master/kernel/sched/core.c"

# Convert to raw URL
RAW_URL=$(echo "$GITHUB_URL" | sed -e 's|github.com|raw.githubusercontent.com|' -e 's|/blob/|/|')

# Fetch content
CODE_CONTENT=$(curl -s -f "$RAW_URL")

# Count lines
LINE_COUNT=$(echo "$CODE_CONTENT" | wc -l | xargs)

echo "Fetched $LINE_COUNT lines from $GITHUB_URL"
```

## Error Handling

- **404 Not Found**: URL is invalid or repository is private
- **Empty response**: Check network connectivity
- **Rate limiting**: GitHub may rate-limit unauthenticated requests (use raw URLs to avoid API limits)

## Notes

- No API key required for public repositories
- Uses native WebFetch tool (via curl)
- Supports any text-based file format
