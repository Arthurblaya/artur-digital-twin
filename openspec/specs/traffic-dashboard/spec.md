# traffic-dashboard Specification

## Purpose

Provide visitors with public aggregate chat usage without exposing personal data or chat content.

## Requirements

### Requirement: Count chat submissions

The app SHALL count chat callbacks and estimate distinct clients in independent UTC hour and day buckets.

#### Scenario: A client sends multiple messages

- **WHEN** a recognized address submits two messages in the same bucket
- **THEN** the request count increases by two and the unique-client count increases by one

#### Scenario: A visitor changes the time range

- **WHEN** the visitor selects a range of up to 48 hours or a longer range
- **THEN** the chart shows hourly or daily counts, respectively, and does not sum hourly unique counts into a daily count

### Requirement: Unauthenticated aggregate-only dashboard

The dashboard SHALL expose only a fixed Grafana chart and aggregate counts without requiring an account.

#### Scenario: A public visitor opens the dashboard

- **WHEN** a visitor opens the external dashboard link without signing in
- **THEN** they can see the chart without access to chat content or client identifiers

#### Scenario: Analytics is unavailable

- **WHEN** the analytics store cannot accept a submission
- **THEN** the conversation proceeds independently of recording the metric
