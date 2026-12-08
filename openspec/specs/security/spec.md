# Security Specification

## Purpose

Protect service credentials and visitor data while allowing public access to the profile chat and aggregate traffic.

## Requirements

### Requirement: Server-side credentials and network isolation

The deployment SHALL keep credentials server-side and expose the chat and dashboard through the HTTPS reverse proxy.

#### Scenario: Repository and image inspection

- **WHEN** an operator inspects tracked files or the Docker build context
- **THEN** the local `.env` and the OpenAI, PostgreSQL, and Grafana credentials are excluded

#### Scenario: Public and private service access

- **WHEN** a visitor accesses the public deployment
- **THEN** Nginx terminates HTTPS, overwrites `X-Real-IP` for the chat, and exposes only the externally shared Grafana dashboard routes
- **AND** Grafana anonymous organization access is disabled, its admin port binds to host loopback, and PostgreSQL has no published host port

### Requirement: Least-privilege analytics access

The deployment SHALL separate the ability to record traffic from the ability to read aggregate traffic.

#### Scenario: Application roles access analytics

- **WHEN** the chat connects using its analytics role
- **THEN** it can execute the traffic recording function without reading private tables or the aggregate view
- **AND** Grafana's role can read the aggregate view without accessing private tables or executing the recording function

### Requirement: Conversation privacy

The application SHALL scope chat history to the visitor's session and keep chat content out of its persistent volumes.

#### Scenario: A message is processed

- **WHEN** a visitor submits a message
- **THEN** OpenAI receives the input needed to classify scope and, for accepted requests, to count tokens and generate an answer. The classification and answer requests set `store=False`
- **AND** PostgreSQL receives neither the message content nor the session identifier

### Requirement: Privacy-preserving traffic reporting

Analytics SHALL publish only UTC bucket timestamps, total submissions, and estimated distinct clients.

#### Scenario: A client address is available

- **WHEN** analytics records a submission
- **THEN** it stores a keyed, bucket-scoped digest for distinct counting without storing the raw address in PostgreSQL
- **AND** hourly and daily identities are independent

#### Scenario: Old traffic is queried

- **WHEN** new traffic is recorded
- **THEN** client digests older than 30 days are removed
- **AND** aggregate rows are retained while the public query shows at most the last 30 days

Proxy access logs are outside the analytics store and may include client addresses.

### Requirement: Portfolio-only chat embedding

The public reverse proxy SHALL allow framing of the digital twin only by the HTTPS portfolio origins.

#### Scenario: An external page embeds the chat

- **WHEN** a browser navigates an iframe to the digital twin
- **THEN** the browser permits the frame under `https://arturblaya.com` and `https://www.arturblaya.com` and blocks other origins using Content Security Policy
- **AND** standalone visits to the chat continue to work
