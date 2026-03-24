# Code Insight Agent 💡

**On-demand code explainer:** Paste a GitHub URL → get a high-level overview + key concepts explanation → delivered to Telegram.

## What It Does

1. **Fetches code** from GitHub URLs (files, gists, raw URLs)
2. **Analyzes code** and detects language automatically
3. **Generates explanation** with overview and key concepts
4. **Sends to Telegram** with formatted output

## Requirements

- OpenClaw runtime (with Lobster support)
- Access to data-ingestion service
- Telegram channel configured

## Quick Start

### 1. Install Dependencies

```bash
./install-dependencies.sh
```

### 2. Configure Environment

```bash
cp .env.example .env
# Edit .env with your values
```

Required variables:
- `DATA_INGESTION_BASE_URL` — Data ingestion service endpoint
- `DATA_INGESTION_ORG_ID` — Your organization ID
- `DATA_INGESTION_AGENT_ID` — Agent ID (code-insight-agent)

### 3. Validate Setup

```bash
./check-environment.sh
```

### 4. Test Workflow

```bash
./test-workflow.sh "https://github.com/owner/repo/blob/main/file.py"
```

### 5. Deploy

Copy this directory to your OpenClaw instance:

```bash
# Copy agent workspace
cp -r workspace/* ~/.openclaw/workspace/

# Copy cron job (optional — for scheduled use)
cp cron/*.json ~/.openclaw/cron/

# Restart gateway
openclaw gateway restart
```

## Usage

### Manual Trigger

Send a message to the agent with a GitHub URL:

```
https://github.com/torvalds/linux/blob/master/kernel/sched/core.c
```

### Scheduled Trigger (Optional)

If you deployed the cron job, the agent will check for URLs on a schedule.

## Supported GitHub URL Formats

- Files: `https://github.com/user/repo/blob/main/file.py`
- Gists: `https://gist.github.com/user/abc123`
- Raw URLs: `https://raw.githubusercontent.com/user/repo/main/file.py`

## Supported Languages

Python, JavaScript, TypeScript, Java, Go, Rust, C, C++, C#, Ruby, PHP, Swift, Kotlin, and more.

## Data Stored

Minimal metrics stored via data-ingestion service:
- Explanation success/failure count
- Lines of code analyzed
- GitHub URL (reference only)
- Language detected

All metrics are optional and can be disabled.

## Troubleshooting

### "Data ingestion service unreachable"
- Check `DATA_INGESTION_BASE_URL` in `.env`
- Ensure service is running (Render free tier has cold starts)

### "GitHub URL not recognized"
- Check URL format matches one of the supported patterns
- Ensure URL is for a public repository

### "No Telegram delivery"
- Verify `message()` tool is configured in OpenClaw
- Check channel configuration

## File Structure

```
code-insight-agent/
├── result-schema.yml            # Data contract
├── README.md                    # This file
├── openclaw.json                # Agent config
├── .env.example                 # Required env vars
├── check-environment.sh         # Environment validator
├── install-dependencies.sh      # Dependency installer
├── test-workflow.sh             # Workflow tester
├── cron/
│   └── code-insight-trigger.json  # Optional cron job
├── workflows/
│   └── main.yaml                # Lobster workflow
├── workspace/
│   ├── SOUL.md                  # Agent persona + orchestration
│   └── IDENTITY.md              # Agent identity
└── skills/
    ├── data-ingestion-openclaw/SKILL.md
    ├── github-code-fetcher/SKILL.md
    ├── code-explanation-generator/SKILL.md
    └── telegram-delivery/SKILL.md
```

## License

MIT
