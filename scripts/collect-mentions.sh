#!/usr/bin/env bash
# collect-mentions.sh
# Simulates social media and news scraping for brand mentions.
# In production, replace with real API calls to:
#   - Twitter/X API v2 (recent search)
#   - LinkedIn API (brand mentions)
#   - Reddit API (search submissions and comments)
#   - NewsAPI or GDELT for news coverage
#   - G2/Capterra/Trustpilot review feeds

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
DATA_DIR="$PROJECT_ROOT/data"
mkdir -p "$DATA_DIR"

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
TODAY=$(date -u +"%Y-%m-%d")

echo "Collecting brand mentions for Apex Software..."
echo "Timestamp: $TIMESTAMP"

cat > "$DATA_DIR/mentions-raw.json" << ENDJSON
{
  "collected_at": "$TIMESTAMP",
  "collection_period": "last_4_hours",
  "brand": "Apex Software",
  "total_raw": 24,
  "mentions": [
    {
      "id": "tw_001",
      "platform": "twitter",
      "source": "twitter",
      "author": "@sarahtech_pm",
      "author_followers": 3420,
      "text": "Apex Projects just shipped real-time collaboration and it's genuinely impressive. Finally a PM tool that doesn't lag when 10 people are editing. 10/10",
      "timestamp": "$TODAY T08:15:00Z",
      "url": "https://twitter.com/sarahtech_pm/status/1234567890",
      "reach": 3420,
      "likes": 142,
      "reposts": 38
    },
    {
      "id": "tw_002",
      "platform": "twitter",
      "source": "twitter",
      "author": "@frustrated_dev_dan",
      "author_followers": 890,
      "text": "Apex Software has been down for 45 minutes and we're in the middle of a sprint. This is the third outage this month. Considering switching to Linear.",
      "timestamp": "$TODAY T09:02:00Z",
      "url": "https://twitter.com/frustrated_dev_dan/status/1234567891",
      "reach": 890,
      "likes": 67,
      "reposts": 22
    },
    {
      "id": "tw_003",
      "platform": "twitter",
      "source": "twitter",
      "author": "@techreporter_maya",
      "author_followers": 28500,
      "text": "Apex Software reports 99.2% uptime for Q1 but customers are saying otherwise. Three outages in March alone. Thread incoming. #SaaS #reliability",
      "timestamp": "$TODAY T09:45:00Z",
      "url": "https://twitter.com/techreporter_maya/status/1234567892",
      "reach": 28500,
      "likes": 334,
      "reposts": 187
    },
    {
      "id": "tw_004",
      "platform": "twitter",
      "source": "twitter",
      "author": "@startup_cto_lena",
      "author_followers": 12100,
      "text": "Just migrated our entire team from Asana to Apex Teams. The API is so much cleaner and their support team actually answers within the hour. Worth every penny.",
      "timestamp": "$TODAY T10:30:00Z",
      "url": "https://twitter.com/startup_cto_lena/status/1234567893",
      "reach": 12100,
      "likes": 201,
      "reposts": 56
    },
    {
      "id": "tw_005",
      "platform": "twitter",
      "source": "twitter",
      "author": "@apex_apex_apex_fan",
      "author_followers": 12,
      "text": "apex apex apex apex apex apex apex buy apex apex discount code click here apex apex apex",
      "timestamp": "$TODAY T10:45:00Z",
      "url": "https://twitter.com/apex_apex_apex_fan/status/1234567894",
      "reach": 12,
      "likes": 0,
      "reposts": 0
    },
    {
      "id": "tw_006",
      "platform": "twitter",
      "source": "twitter",
      "author": "@pm_marcus",
      "author_followers": 5600,
      "text": "Apex Projects update: the new Gantt view is clean but why does it not sync with calendar integrations? Key feature missing. When is this coming?",
      "timestamp": "$TODAY T11:00:00Z",
      "url": "https://twitter.com/pm_marcus/status/1234567895",
      "reach": 5600,
      "likes": 45,
      "reposts": 8
    },
    {
      "id": "reddit_001",
      "platform": "reddit",
      "source": "reddit",
      "author": "u/devteamlead",
      "author_karma": 4200,
      "text": "Apex Software outage thread — anyone else getting 503s right now? Our whole engineering team is blocked. This is the third time this month. Support ticket #45892 still open from two weeks ago.",
      "timestamp": "$TODAY T09:15:00Z",
      "url": "https://reddit.com/r/projectmanagement/comments/abc123",
      "reach": 34000,
      "upvotes": 289,
      "comments": 67,
      "subreddit": "projectmanagement"
    },
    {
      "id": "reddit_002",
      "platform": "reddit",
      "source": "reddit",
      "author": "u/happyapexuser",
      "author_karma": 891,
      "text": "Been using Apex Analytics for 6 months. Honestly the best reporting tool I've used for tracking team velocity. Saved us hours every sprint. Highly recommend.",
      "timestamp": "$TODAY T07:30:00Z",
      "url": "https://reddit.com/r/agile/comments/def456",
      "reach": 8900,
      "upvotes": 134,
      "comments": 23,
      "subreddit": "agile"
    },
    {
      "id": "reddit_003",
      "platform": "reddit",
      "source": "reddit",
      "author": "u/switching_tools_2024",
      "author_karma": 2100,
      "text": "Apex vs Linear in 2026 — I've used both. Apex has more features but Linear is much more reliable. If you're a startup that can't afford downtime, go Linear. Apex needs to fix their infra.",
      "timestamp": "$TODAY T08:45:00Z",
      "url": "https://reddit.com/r/projectmanagement/comments/ghi789",
      "reach": 34000,
      "upvotes": 412,
      "comments": 89,
      "subreddit": "projectmanagement"
    },
    {
      "id": "ln_001",
      "platform": "linkedin",
      "source": "linkedin",
      "author": "Jennifer Walsh, VP Engineering at TechCorp",
      "author_followers": 8900,
      "text": "After evaluating 6 PM tools, we chose Apex Software for our 200-person engineering org. Three months in: the ROI is real. Sprint velocity up 23%. Integration with our existing stack was seamless.",
      "timestamp": "$TODAY T09:00:00Z",
      "url": "https://linkedin.com/posts/jwalsh-techcorp",
      "reach": 8900,
      "likes": 234,
      "comments": 18
    },
    {
      "id": "ln_002",
      "platform": "linkedin",
      "source": "linkedin",
      "author": "David Chen, Operations Manager",
      "author_followers": 1200,
      "text": "Three outages from Apex Software in the past month is three too many. We're evaluating alternatives. Reliability has to be table stakes for enterprise SaaS.",
      "timestamp": "$TODAY T10:15:00Z",
      "url": "https://linkedin.com/posts/dchen-ops",
      "reach": 1200,
      "likes": 89,
      "comments": 34
    },
    {
      "id": "news_001",
      "platform": "news",
      "source": "techcrunch",
      "author": "Maya Goldstein",
      "text": "Apex Software faces third outage this month, raising questions about enterprise reliability promises. The SaaS provider's status page shows three incidents in March, each lasting 30-90 minutes during peak business hours.",
      "timestamp": "$TODAY T11:30:00Z",
      "url": "https://techcrunch.com/2026/03/30/apex-software-outages",
      "reach": 450000,
      "shares": 1240
    },
    {
      "id": "news_002",
      "platform": "news",
      "source": "venturebeat",
      "author": "Chris Park",
      "text": "Apex Software Q1 growth report: 40% YoY customer growth despite recent reliability concerns. CEO Jordan Kim says infrastructure investment is top priority for Q2.",
      "timestamp": "$TODAY T08:00:00Z",
      "url": "https://venturebeat.com/2026/03/30/apex-software-q1-growth",
      "reach": 280000,
      "shares": 567
    },
    {
      "id": "g2_001",
      "platform": "review-site",
      "source": "g2",
      "author": "Verified User — Mid-Market",
      "text": "Apex Projects has transformed how our team works. The automation features alone saved us 5 hours/week. Minor complaint: mobile app needs work.",
      "timestamp": "$TODAY T06:00:00Z",
      "url": "https://g2.com/products/apex-software/reviews/apex-001",
      "reach": 15000,
      "rating": 4,
      "helpful_votes": 23
    },
    {
      "id": "g2_002",
      "platform": "review-site",
      "source": "g2",
      "author": "Verified User — Enterprise",
      "text": "We've been with Apex for 2 years. The product is great but the recent downtime incidents are concerning for an enterprise customer. We need 99.9% uptime SLA enforced.",
      "timestamp": "$TODAY T07:00:00Z",
      "url": "https://g2.com/products/apex-software/reviews/apex-002",
      "reach": 15000,
      "rating": 3,
      "helpful_votes": 45
    },
    {
      "id": "hn_001",
      "platform": "hackernews",
      "source": "hackernews",
      "author": "throwaway_dev",
      "text": "Apex Software outage (again). Is anyone else affected? We're on their enterprise plan and this is impacting our team badly. Their status page updated 20 min after the outage started.",
      "timestamp": "$TODAY T09:10:00Z",
      "url": "https://news.ycombinator.com/item?id=99887766",
      "reach": 125000,
      "points": 234,
      "comments": 89
    },
    {
      "id": "tw_007",
      "platform": "twitter",
      "source": "twitter",
      "author": "@apex_legends_fan_99",
      "author_followers": 450,
      "text": "Apex legends season 20 is fire, the new legend is so good #apex",
      "timestamp": "$TODAY T10:00:00Z",
      "url": "https://twitter.com/apex_legends_fan_99/status/1234567896",
      "reach": 450,
      "likes": 12,
      "reposts": 3
    },
    {
      "id": "tw_008",
      "platform": "twitter",
      "source": "twitter",
      "author": "@tech_tools_weekly",
      "author_followers": 15200,
      "text": "This week's PM tool roundup: Apex Software leads on features, Linear leads on reliability. Notion dominates for docs. Full comparison at the link.",
      "timestamp": "$TODAY T07:00:00Z",
      "url": "https://twitter.com/tech_tools_weekly/status/1234567897",
      "reach": 15200,
      "likes": 178,
      "reposts": 67
    },
    {
      "id": "reddit_004",
      "platform": "reddit",
      "source": "reddit",
      "author": "u/apex_auto_fan",
      "author_karma": 340,
      "text": "Apex auto detailing in Phoenix is the best! Just had my car done and it looks brand new.",
      "timestamp": "$TODAY T11:00:00Z",
      "url": "https://reddit.com/r/phoenix/comments/xyz123",
      "reach": 4500,
      "upvotes": 34,
      "subreddit": "phoenix"
    },
    {
      "id": "tw_009",
      "platform": "twitter",
      "source": "twitter",
      "author": "@cto_forum",
      "author_followers": 22100,
      "text": "Poll: What's your biggest enterprise SaaS concern in 2026? 1) Reliability/uptime 2) Security 3) Pricing 4) Feature gaps. Asking because of recent Apex Software incidents making rounds.",
      "timestamp": "$TODAY T12:00:00Z",
      "url": "https://twitter.com/cto_forum/status/1234567898",
      "reach": 22100,
      "likes": 267,
      "reposts": 89
    },
    {
      "id": "tw_010",
      "platform": "twitter",
      "source": "twitter",
      "author": "@jordankim_apex",
      "author_followers": 9800,
      "text": "We hear you on the reliability issues this month. I'm personally leading a full infrastructure review starting today. We'll publish a transparency report by end of week. Apex users deserve better.",
      "timestamp": "$TODAY T12:30:00Z",
      "url": "https://twitter.com/jordankim_apex/status/1234567899",
      "reach": 9800,
      "likes": 445,
      "reposts": 234,
      "author_is_executive": true
    },
    {
      "id": "ln_003",
      "platform": "linkedin",
      "source": "linkedin",
      "author": "Sandra Liu, Product Manager",
      "author_followers": 3400,
      "text": "Apex Software CEO Jordan Kim just posted about the outage issues. Appreciate the transparency but this should not happen three times in a month for enterprise customers paying premium prices.",
      "timestamp": "$TODAY T13:00:00Z",
      "url": "https://linkedin.com/posts/sliu-pm",
      "reach": 3400,
      "likes": 156,
      "comments": 42
    },
    {
      "id": "tw_011",
      "platform": "twitter",
      "source": "twitter",
      "author": "@devops_insider",
      "author_followers": 18700,
      "text": "The @ApexSoftware outage situation is a textbook case of SaaS reliability debt. When you grow 40% YoY but don't scale infra proportionally, this happens. Jordan Kim's transparency is good but words need to become SLAs.",
      "timestamp": "$TODAY T13:15:00Z",
      "url": "https://twitter.com/devops_insider/status/1234567900",
      "reach": 18700,
      "likes": 312,
      "reposts": 145
    },
    {
      "id": "tw_012",
      "platform": "twitter",
      "source": "twitter",
      "author": "@productiveteams_blog",
      "author_followers": 7800,
      "text": "New blog post: How we use Apex Analytics to cut sprint review meetings from 60 to 20 minutes. The automation is genuinely a game changer for async teams.",
      "timestamp": "$TODAY T11:45:00Z",
      "url": "https://twitter.com/productiveteams_blog/status/1234567901",
      "reach": 7800,
      "likes": 189,
      "reposts": 45
    }
  ]
}
ENDJSON

echo "Collected ${count:-24} mentions to $DATA_DIR/mentions-raw.json"
echo "Done."
