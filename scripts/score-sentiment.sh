#!/usr/bin/env bash
# score-sentiment.sh
# Computes per-mention sentiment scores using keyword/pattern matching.
# In production, replace or augment with a real sentiment API:
#   - AWS Comprehend (sentiment + key phrases)
#   - Google Natural Language API
#   - HuggingFace Inference API (distilbert-sst2 or similar)
#   - OpenAI embeddings + classification

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
DATA_DIR="$PROJECT_ROOT/data"

INPUT="$DATA_DIR/mentions-validated.json"
OUTPUT="$DATA_DIR/sentiment-scored.json"

if [ ! -f "$INPUT" ]; then
  echo "ERROR: $INPUT not found. Run validate-mentions phase first." >&2
  exit 1
fi

echo "Scoring sentiment for validated mentions..."

# Use Python for JSON processing and sentiment scoring
python3 << 'PYEOF'
import json
import re
import sys
import os
from pathlib import Path

data_dir = Path(os.environ.get("DATA_DIR", "data"))
input_path = data_dir / "mentions-validated.json"
output_path = data_dir / "sentiment-scored.json"
history_dir = data_dir / "history"

# Keyword-based sentiment scoring
# Each entry: (pattern, score_adjustment, weight)
POSITIVE_SIGNALS = [
    (r'\b(excellent|outstanding|exceptional|perfect|flawless)\b', 0.9, 1.0),
    (r'\b(great|amazing|awesome|fantastic|wonderful|love|best)\b', 0.7, 0.9),
    (r'\b(good|nice|helpful|solid|reliable|recommend)\b', 0.4, 0.7),
    (r'\b(improved|fixed|resolved|fast|quick|easy|clean|smooth)\b', 0.3, 0.6),
    (r'\b(thank you|thanks|appreciate|grateful)\b', 0.3, 0.5),
    (r'\b(ROI|save|saved|efficient|productivity|velocity)\b', 0.4, 0.7),
    (r'\b(impressed|satisfied|happy|pleased|glad)\b', 0.5, 0.8),
    (r'\bworth every penny\b', 0.8, 1.0),
    (r'\bgame changer\b', 0.7, 0.9),
    (r'\b10/10\b', 0.9, 1.0),
    (r'\bhighly recommend\b', 0.8, 1.0),
]

NEGATIVE_SIGNALS = [
    (r'\b(terrible|awful|horrible|worst|disaster|catastrophic)\b', -0.9, 1.0),
    (r'\b(bad|poor|frustrat|disappoint|annoy|broken)\b', -0.6, 0.9),
    (r'\b(down|outage|offline|unavailable|504|503|error)\b', -0.7, 1.0),
    (r'\b(slow|lag|latency|timeout)\b', -0.4, 0.7),
    (r'\b(switching|leaving|cancel|churn|alternative|competitor)\b', -0.6, 0.9),
    (r'\b(concern|issue|problem|bug|missing|lacking)\b', -0.3, 0.6),
    (r'\b(third time|again|another|recurring|repeat)\b', -0.4, 0.7),
    (r'\bnot acceptable\b', -0.7, 1.0),
    (r'\btoo many\b', -0.3, 0.5),
    (r'\bshould not happen\b', -0.6, 0.9),
    (r'\bneed to fix\b', -0.4, 0.7),
]

NEUTRALIZING_SIGNALS = [
    r'\b(but|however|although|despite|yet|while)\b',
]

def score_text(text):
    text_lower = text.lower()
    scores = []

    for pattern, score, weight in POSITIVE_SIGNALS:
        matches = len(re.findall(pattern, text_lower))
        if matches:
            scores.append(score * weight * min(matches, 2))

    for pattern, score, weight in NEGATIVE_SIGNALS:
        matches = len(re.findall(pattern, text_lower))
        if matches:
            scores.append(score * weight * min(matches, 2))

    # Check for neutralizing conjunctions (mixed sentiment)
    has_contrast = any(re.search(p, text_lower) for p in NEUTRALIZING_SIGNALS)

    if not scores:
        return 0.0

    raw_score = sum(scores) / (len(scores) + 0.5)

    # Clamp to [-1.0, 1.0]
    clamped = max(-1.0, min(1.0, raw_score))

    # Reduce extremity for mixed-signal text
    if has_contrast and abs(clamped) > 0.3:
        clamped *= 0.7

    return round(clamped, 3)

def classify_sentiment(score):
    if score >= 0.3:
        return "positive"
    elif score <= -0.3:
        return "negative"
    return "neutral"

with open(input_path) as f:
    data = json.load(f)

mentions = data.get("mentions", [])
scored = []
platform_stats = {}

for mention in mentions:
    score = score_text(mention.get("text", ""))
    sentiment_label = classify_sentiment(score)

    scored_mention = {
        **mention,
        "sentiment_score": score,
        "sentiment_label": sentiment_label,
    }
    scored.append(scored_mention)

    platform = mention.get("platform", "unknown")
    if platform not in platform_stats:
        platform_stats[platform] = {"count": 0, "total_score": 0.0, "positive": 0, "negative": 0, "neutral": 0}
    platform_stats[platform]["count"] += 1
    platform_stats[platform]["total_score"] += score
    platform_stats[platform][sentiment_label] += 1

# Aggregate metrics
total = len(scored)
overall_score = round(sum(m["sentiment_score"] for m in scored) / total, 3) if total else 0.0

# Reach-weighted score
total_reach = sum(m.get("reach", 1) for m in scored)
weighted_score = round(
    sum(m["sentiment_score"] * m.get("reach", 1) for m in scored) / total_reach, 3
) if total_reach else overall_score

platform_summary = {
    p: {
        "count": s["count"],
        "avg_sentiment": round(s["total_score"] / s["count"], 3),
        "positive_pct": round(s["positive"] / s["count"] * 100, 1),
        "negative_pct": round(s["negative"] / s["count"] * 100, 1),
    }
    for p, s in platform_stats.items()
}

output = {
    "scored_at": data.get("collected_at", ""),
    "total_mentions": total,
    "aggregate": {
        "overall_sentiment": overall_score,
        "reach_weighted_sentiment": weighted_score,
        "positive_count": sum(1 for m in scored if m["sentiment_label"] == "positive"),
        "neutral_count": sum(1 for m in scored if m["sentiment_label"] == "neutral"),
        "negative_count": sum(1 for m in scored if m["sentiment_label"] == "negative"),
    },
    "by_platform": platform_summary,
    "mentions": scored,
}

with open(output_path, "w") as f:
    json.dump(output, f, indent=2)

print(f"Scored {total} mentions")
print(f"Overall sentiment: {overall_score:.3f} (reach-weighted: {weighted_score:.3f})")
print(f"Positive: {output['aggregate']['positive_count']} | Neutral: {output['aggregate']['neutral_count']} | Negative: {output['aggregate']['negative_count']}")
PYEOF

echo "Sentiment scoring complete. Output: $OUTPUT"
