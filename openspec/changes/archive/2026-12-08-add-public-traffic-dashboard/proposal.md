## Why

Publish aggregate traffic for the digital twin without revealing visitors' conversations or identifiers.

## What Changes

- Count chat submissions and estimate distinct visitors in UTC hour and day buckets.
- Publish one Grafana chart and document the application's behavior and security.

## Capabilities

### New Capabilities

- `traffic-dashboard`: Public aggregate chat traffic reporting.

### Modified Capabilities

None.

## Impact

Adds an isolated PostgreSQL store, a Grafana instance, and a public HTTPS route.
