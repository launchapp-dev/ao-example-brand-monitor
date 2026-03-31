# Brand Monitoring & Crisis Detection Pipeline

An autonomous brand health monitoring system that continuously scrapes social media mentions and news, performs sentiment analysis, detects emerging crises with severity scoring, alerts the PR team with response drafts, and publishes weekly brand health reports.

## Workflow Diagram

```
Every 4 hours (cron) / on-demand
         │
         ▼
┌─────────────────────┐
│  collect-mentions   │  bash: scripts/collect-mentions.sh
│  (command phase)    │  → data/mentions-raw.json
└─────────┬───────────┘
          │
          ▼
┌─────────────────────┐
│  validate-mentions  │  agent: mention-scanner (haiku)
│                     │  dedup, filter spam, categorize
└─────────┬───────────┘  → data/mentions-validated.json
          │
          ▼
┌─────────────────────┐
│   score-sentiment   │  bash: scripts/score-sentiment.sh
│   (command phase)   │  keyword-based -1.0 to +1.0 scoring
└─────────┬───────────┘  → data/sentiment-scored.json
          │
          ▼
┌─────────────────────┐
│  analyze-sentiment  │  agent: sentiment-analyst (sonnet)
│                     │  emotion, topic clusters, trend vs baseline
└─────────┬───────────┘  → data/sentiment-analysis.json
          │
          ▼
┌──────────────────────┐
│ competitive-         │  agent: competitive-analyst (haiku)
│ comparison           │  share of voice, sentiment rank, gaps
└──────────┬───────────┘  → data/competitive-report.json
           │
           ▼
┌──────────────────────┐
│   detect-crisis      │  agent: crisis-detector (sonnet)
│   DECISION PHASE     │  sequential-thinking to evaluate 7 indicators
└────────┬─────────────┘  → data/crisis-assessment.json
         │
    verdict?
    ┌─────┴──────┐
nominal/watch  alert/crisis
    │              │
    │              ▼
    │    ┌──────────────────┐
    │    │  draft-response  │  agent: crisis-responder (sonnet)
    │    │                  │  platform drafts, talking points, brief
    │    └────────┬─────────┘  → output/crisis-response.md
    │             │              output/escalation-brief.md
    └──────┬──────┘
           │
           ▼
┌──────────────────────┐
│  generate-report     │  agent: brand-reporter (sonnet)
│                      │  executive dashboard, all metrics
└──────────────────────┘  → reports/brand-health-YYYY-MM-DD.md
```

## Quick Start

```bash
cd examples/brand-monitor
ao daemon start

# Run full monitoring cycle now
ao workflow run daily-monitoring

# Quick crisis check (skip competitive + reporting)
ao workflow run crisis-check

# Watch live
ao daemon stream --pretty
```

Schedules run automatically:
- **Every 4 hours**: `daily-monitoring` — continuous brand pulse
- **Monday 8:00 AM**: `weekly-summary` — full weekly report

## Agents

| Agent | Model | Role |
|---|---|---|
| **mention-scanner** | claude-haiku-4-5 | Validates, deduplicates, and categorizes raw mentions |
| **sentiment-analyst** | claude-sonnet-4-6 | Deep sentiment analysis — emotion, topic clusters, trend vs baseline |
| **competitive-analyst** | claude-haiku-4-5 | Share of voice, sentiment rank, competitive gap analysis |
| **crisis-detector** | claude-sonnet-4-6 | Evaluates 7 crisis indicators, issues severity verdict |
| **crisis-responder** | claude-sonnet-4-6 | Drafts platform responses, talking points, escalation brief |
| **brand-reporter** | claude-sonnet-4-6 | Compiles executive brand health report with recommendations |

## AO Features Demonstrated

| Feature | Where |
|---|---|
| **Scheduled workflows** | `schedules.yaml` — every 4h + weekly Monday |
| **Decision contracts** | `detect-crisis` phase — verdict: nominal/watch/alert/crisis |
| **Conditional branching** | `draft-response` only triggered on alert/crisis verdict |
| **Multi-agent pipeline** | 6 specialized agents, each with a focused role |
| **Command phases** | `collect-mentions` and `score-sentiment` run bash scripts |
| **Output contracts** | Structured JSON artifacts at every stage of the pipeline |
| **Model variety** | Haiku for fast classification, Sonnet for deep analysis |
| **Historical trend analysis** | `analyze-sentiment` compares vs 7-day/30-day baselines |
| **Multiple workflows** | `daily-monitoring`, `crisis-check`, `weekly-summary` |

## Directory Structure

```
brand-monitor/
├── .ao/workflows/
│   ├── agents.yaml          # 6 agent profiles
│   ├── phases.yaml          # 8 phase definitions
│   ├── workflows.yaml       # 3 workflow pipelines
│   ├── mcp-servers.yaml     # filesystem + sequential-thinking
│   └── schedules.yaml       # every 4h + weekly Monday
├── config/
│   ├── brand-profile.yaml   # Brand name, keywords, executives, platforms
│   ├── competitors.yaml     # 5 competitor brands with keywords
│   ├── crisis-thresholds.yaml  # Numeric thresholds: watch/alert/crisis
│   ├── brand-voice.yaml     # Tone guidelines, do/don't say
│   ├── response-templates.md  # 4 response templates by crisis type
│   └── report-template.md   # Weekly report structure
├── scripts/
│   ├── collect-mentions.sh  # Simulates social/news scraping
│   └── score-sentiment.sh   # Keyword-based sentiment scoring (Python)
├── data/
│   ├── history/             # Daily summary files for trend analysis
│   ├── competitive-mentions.json  # Seeded competitor data
│   ├── mentions-raw.json    # (generated each run)
│   ├── mentions-validated.json  # (generated each run)
│   ├── sentiment-scored.json    # (generated each run)
│   ├── sentiment-analysis.json  # (generated each run)
│   ├── competitive-report.json  # (generated each run)
│   └── crisis-assessment.json   # (generated each run)
├── output/
│   ├── crisis-response.md   # (generated on alert/crisis)
│   └── escalation-brief.md  # (generated on alert/crisis)
└── reports/
    └── brand-health-*.md    # Weekly reports (appended each cycle)
```

## Requirements

### API Keys / Tools
| Requirement | Purpose | Required? |
|---|---|---|
| `node` + `npx` | Run MCP servers | Yes |
| `python3` | Sentiment scoring script | Yes |
| Twitter/X API v2 | Real mention collection | Production only |
| NewsAPI or GDELT | Real news monitoring | Production only |
| Reddit API | Real forum monitoring | Production only |

### Simulated Data
The included `scripts/collect-mentions.sh` generates realistic sample data with:
- 24 raw mentions across 6 platforms (Twitter, Reddit, LinkedIn, HackerNews, G2, TechCrunch)
- A realistic ongoing reliability/outage crisis scenario
- Spam and irrelevant mentions to test filtering
- Mixed sentiment including executive mentions and viral negative posts

### Adapting for Production
Replace `scripts/collect-mentions.sh` with real API calls. The rest of the pipeline
works with any source that writes the same JSON schema to `data/mentions-raw.json`.

See the script for the expected mention schema and platform documentation links.

## Sample Output

After a run with the included data, expect:
- **Crisis verdict**: `alert` (three outages, viral tech press coverage, competitive displacement by Linear)
- **Reports**: `reports/brand-health-YYYY-MM-DD.md` with executive summary
- **Response drafts**: `output/crisis-response.md` with Twitter, LinkedIn, and press statements
- **Escalation brief**: `output/escalation-brief.md` with recommended actions and owner assignments
