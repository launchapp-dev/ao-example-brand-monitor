# Brand Monitoring & Crisis Detection Pipeline — Build Plan

## Overview

An autonomous brand health monitoring system that continuously scrapes mentions and news, performs sentiment analysis, detects emerging crises, alerts stakeholders, generates response drafts, and produces weekly brand health reports.

This example demonstrates AO as a **real-time operational intelligence system** — not a coding tool, but a production monitoring pipeline that could run 24/7 for a PR/comms team.

## Data Flow

```
scripts/collect-mentions.sh (simulate social/news scrape)
    → data/mentions-raw.json
        → mention-validator agent (validate-mentions phase)
            → data/mentions-validated.json
                → scripts/score-sentiment.sh (compute sentiment scores)
                    → data/sentiment-scored.json
                        → sentiment-analyst agent (analyze-sentiment phase)
                            → data/sentiment-analysis.json
                                → competitive-analyst agent (competitive-comparison phase)
                                    → data/competitive-report.json
                                        → crisis-detector agent (detect-crisis phase) — DECISION
                                            │
                                            ├─ nominal/watch → reporter agent (generate-report)
                                            └─ alert/crisis → crisis-responder agent (draft-response)
                                                                → reporter agent (generate-report)
```

## Agents

| Agent | Model | Role |
|---|---|---|
| **mention-scanner** | claude-haiku-4-5 | Validates, deduplicates, and categorizes raw mentions |
| **sentiment-analyst** | claude-sonnet-4-6 | Deep sentiment analysis — tone, emotion, topic clustering |
| **competitive-analyst** | claude-haiku-4-5 | Compares brand sentiment vs competitors |
| **crisis-detector** | claude-sonnet-4-6 | Detects anomalies, issues severity verdict |
| **crisis-responder** | claude-sonnet-4-6 | Drafts rapid response statements and talking points |
| **brand-reporter** | claude-sonnet-4-6 | Compiles brand health reports and dashboards |

## Phases

### 1. `collect-mentions` (command)
- Runs `scripts/collect-mentions.sh` to simulate social media and news scraping
- Produces `data/mentions-raw.json` with structured mention objects
- Each mention: source, author, text, timestamp, platform, url, reach

### 2. `validate-mentions` (agent: mention-scanner)
- Reads raw mentions, deduplicates, filters spam/irrelevant
- Categorizes by: product, service, executive, competitor, general
- Tags mention type: praise, complaint, question, news, review
- Writes `data/mentions-validated.json`

### 3. `score-sentiment` (command)
- Runs `scripts/score-sentiment.sh` — computes per-mention sentiment scores
- Assigns sentiment: -1.0 to +1.0 scale
- Calculates aggregate metrics: mean, std dev, volume by platform
- Writes `data/sentiment-scored.json`

### 4. `analyze-sentiment` (agent: sentiment-analyst)
- Reads scored mentions + historical data from `data/history/`
- Performs deep analysis: emotion classification, topic clustering, trend detection
- Identifies emerging narratives (positive or negative)
- Compares current period vs 7-day and 30-day baselines
- Writes `data/sentiment-analysis.json`

### 5. `competitive-comparison` (agent: competitive-analyst)
- Reads `config/competitors.yaml` for competitor brand list
- Reads `data/sentiment-analysis.json` for own-brand context
- Reads `data/competitive-mentions.json` (seeded competitor data)
- Compares share of voice, sentiment differential, topic overlap
- Writes `data/competitive-report.json`

### 6. `detect-crisis` (agent: crisis-detector) — DECISION PHASE
- Reads sentiment analysis + competitive report + `config/crisis-thresholds.yaml`
- Uses sequential-thinking to evaluate crisis indicators:
  - Sentiment drop > 0.3 from baseline
  - Negative mention volume spike > 2x normal
  - Viral complaint (single mention > 10k reach with negative sentiment)
  - Executive/leadership mentions with negative sentiment
  - Competitor gaining during own-brand dip
- Issues verdict: `nominal` | `watch` | `alert` | `crisis`
- Writes `data/crisis-assessment.json` with severity, triggers, and evidence

### 7. `draft-response` (agent: crisis-responder) — only on alert/crisis
- Reads crisis assessment + `config/brand-voice.yaml` + `config/response-templates.md`
- Drafts platform-specific response statements
- Generates internal talking points for PR team
- Creates escalation brief with recommended actions
- Writes `output/crisis-response.md` and `output/escalation-brief.md`

### 8. `generate-report` (agent: brand-reporter)
- Reads all data artifacts + config/report-template.md
- Compiles comprehensive brand health report
- Includes: sentiment trends, top mentions, competitive position, crisis status, recommendations
- Writes `reports/brand-health-YYYY-MM-DD.md`

## Workflow Routing

### `daily-monitoring` (default)
```
collect-mentions → validate-mentions → score-sentiment → analyze-sentiment
→ competitive-comparison → detect-crisis
    → nominal/watch: generate-report
    → alert/crisis: draft-response → generate-report
```

### `crisis-check`
Quick severity check — skip competitive analysis and reporting:
```
collect-mentions → validate-mentions → score-sentiment → analyze-sentiment → detect-crisis
```

### `weekly-summary`
Full pipeline with enhanced reporting:
```
collect-mentions → validate-mentions → score-sentiment → analyze-sentiment
→ competitive-comparison → detect-crisis → draft-response (if needed) → generate-report
```

## Config Files

| File | Purpose |
|---|---|
| `config/brand-profile.yaml` | Brand name, products, executives, keywords to monitor |
| `config/competitors.yaml` | Competitor brands and their tracked keywords |
| `config/crisis-thresholds.yaml` | Numeric thresholds for each severity level |
| `config/brand-voice.yaml` | Brand voice guidelines for response drafting |
| `config/response-templates.md` | Template structures for different crisis types |
| `config/report-template.md` | Weekly report structure and sections |

## Scripts

| Script | Purpose |
|---|---|
| `scripts/collect-mentions.sh` | Simulates social/news scraping (generates realistic mention data) |
| `scripts/score-sentiment.sh` | Computes sentiment scores using keyword/pattern matching |

## Schedules

- Every 4 hours: `daily-monitoring` — continuous brand pulse
- Monday 8:00 AM: `weekly-summary` — comprehensive weekly report

## Features Demonstrated

- **Scheduled workflows** — continuous monitoring on cron
- **Decision contracts** — crisis severity routing (nominal/watch/alert/crisis)
- **Conditional branching** — crisis-response phase only runs on alert/crisis
- **Multi-agent pipeline** — 6 specialized agents with clear responsibilities
- **Command phases** — shell scripts for data collection and scoring
- **Output contracts** — structured JSON artifacts at every stage
- **Historical comparison** — trend analysis against rolling baselines
- **Model variety** — haiku for fast classification, sonnet for deep analysis
