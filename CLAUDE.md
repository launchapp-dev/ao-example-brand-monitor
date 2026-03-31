# Brand Monitor — Project Context

## What This Is

An autonomous brand health monitoring pipeline for Apex Software (a fictional B2B SaaS company).
The pipeline runs every 4 hours via cron, collects brand mentions, analyzes sentiment, checks
competitive position, detects crises, and generates reports.

## Brand Context

**Company**: Apex Software — B2B SaaS project management platform
**Products**: Apex Projects, Apex Teams, Apex Analytics, ApexAPI
**Key competitors**: Monday.com, Asana, Notion, ClickUp, Linear
**Crisis scenario (seeded data)**: Three service outages in March 2026 are generating negative press
and competitor displacement risk (Linear gaining share on reliability narrative)

## Data Pipeline

Data flows strictly in one direction through named JSON files:
```
mentions-raw.json → mentions-validated.json → sentiment-scored.json
    → sentiment-analysis.json → competitive-report.json → crisis-assessment.json
    → (if alert/crisis) crisis-response.md + escalation-brief.md
    → reports/brand-health-YYYY-MM-DD.md
```

Each phase reads its expected input file and writes its output file. Do not skip steps or
write to a file that belongs to a downstream phase.

## Agent Responsibilities

- **mention-scanner**: Only validates and categorizes. Does not score sentiment.
- **sentiment-analyst**: Reads scored data; does NOT re-score. Focuses on trends and patterns.
- **competitive-analyst**: Reads own-brand analysis + competitor data. Does not re-analyze own brand.
- **crisis-detector**: Decision-maker. Must emit a verdict JSON as the LAST line of output.
- **crisis-responder**: Only runs when verdict is `alert` or `crisis`. Writes response drafts only.
- **brand-reporter**: Reads all artifacts. Writes the final report. Does not modify other files.

## Crisis Severity Levels

| Level | Meaning | Action |
|---|---|---|
| `nominal` | All normal | Proceed to reporting |
| `watch` | Elevated monitoring warranted | Proceed to reporting, flag items |
| `alert` | PR team review needed | Draft response + report |
| `crisis` | Immediate PR action required | Draft response + report + escalate |

## Config Files — Do Not Modify Unless Instructed

- `config/brand-profile.yaml` — brand identity and monitoring keywords
- `config/crisis-thresholds.yaml` — numeric thresholds (tuned for this brand's baseline)
- `config/brand-voice.yaml` — tone and communication guidelines
- `config/competitors.yaml` — competitor list and their keywords

## Historical Data

`data/history/` contains daily summary files (`YYYY-MM-DD-daily.json`).
The sentiment-analyst agent loads these for baseline comparison.
New summaries should be appended after each run cycle.

7-day baseline for this brand: ~0.28 overall sentiment
30-day baseline: ~0.29 overall sentiment
The current data is showing ~0.05–0.10 — well below baselines (outage crisis active).

## Scripts

Both scripts in `scripts/` are runnable and produce deterministic output from the included
seed data. `score-sentiment.sh` requires Python 3 and uses keyword-pattern scoring.
For production, replace the data collection script with real API calls.

## Output Directory Conventions

- `data/` — intermediate artifacts (overwritten each run)
- `output/` — crisis response drafts (overwritten when crisis is active)
- `reports/` — accumulated report archive (one file per run, named by date)
