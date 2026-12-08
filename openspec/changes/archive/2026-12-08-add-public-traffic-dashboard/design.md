## Context

The public site already routes through Nginx. Visitor counts should remain separate from OpenAI quotas.

## Decisions

- Record chat callbacks before validation so rate-limited submissions are included. Page views and requests rejected before the callback are outside this metric.
- Compute distinct clients per UTC bucket with keyed, bucket-scoped IP digests. Grafana receives counts through a read-only view. Raw addresses and chat content are excluded.
- Externally share a single Grafana dashboard with a fixed query. Show hourly buckets for ranges of up to 48 hours and daily buckets for longer ranges.
- Apply a short database timeout. Analytics failures leave the chat available.
