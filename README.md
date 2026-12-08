# Artur Digital Twin

A public portfolio chatbot that answers questions about Artur Blaya's work, skills, and teaching from a maintained professional profile. A separate public Grafana chart shows aggregate chat traffic.

| Service | Production |
| --- | --- |
| Digital twin | [twin.arturblaya.com](https://twin.arturblaya.com/) |
| Traffic dashboard | [twin-stats.arturblaya.com](https://twin-stats.arturblaya.com/) |

## Architecture

```text
Browser -> Nginx (HTTPS) -> Gradio / Python -> OpenAI Responses API
                 |
                 +-------> Grafana <- read-only aggregate view
                                            |
                                       PostgreSQL
                                            ^
                                   chat submissions
```

| File | Purpose |
| --- | --- |
| [profile.md](profile.md) | Public facts supplied to the model |
| [config.toml](config.toml) | Model, context, and request quotas |
| [compose.yaml](compose.yaml) | Application, Grafana, and database services |
| [monitoring/](monitoring/) | Database initialization, dashboard provisioning, and public sharing |
| [deploy/](deploy/) | Versioned reverse-proxy configuration |
| [openspec/specs/](openspec/specs/) | Functional requirements and acceptance scenarios |
| [docs/SECURITY.md](docs/SECURITY.md) | Security, privacy, and operational boundaries |

## Run the chat locally

Copy `.env.example` to `.env` and set `OPENAI_API_KEY`. Running the container directly skips analytics.

```sh
docker build -t artur-digital-twin .
docker run --rm --env-file .env -p 127.0.0.1:7860:7860 artur-digital-twin
```

Open [the local chat](http://127.0.0.1:7860/).

## Deploy the full stack

1. Set the OpenAI key and the four independent database and Grafana passwords from `.env.example` in the server's `.env`.
2. Run `docker compose up -d --build --wait`. The external network `artur-blaya-public-network` must exist.
3. Load `GRAFANA_ADMIN_PASSWORD` into the deployment shell and run `python3 monitoring/publish.py` on the host. This enables external sharing through Grafana's loopback admin endpoint.
4. Apply the routes in [deploy/sites.conf.example](deploy/sites.conf.example) and their matching includes to the reverse proxy. Configure DNS and HTTPS for both hostnames. The proxy must overwrite `X-Real-IP` on requests it forwards to Gradio.

PostgreSQL initializes roles and schema on an empty data volume. Keep the initialized volume across application updates. Changing a database password in the environment alone does not rotate existing PostgreSQL credentials.

## Traffic dashboard

The chart counts chat submissions reaching Python, including rejected prompts and rate-limited messages. It excludes page views, static assets, and requests that never reach the callback. Distinct client IPs estimate unique visitors within each bucket. Shared connections can undercount people and changing IPs can overcount them.

Use a time range of up to 48 hours for hourly data or a longer range for daily data. The chart includes at most 30 days, uses UTC, and starts collecting when the dashboard stack is deployed.

## Development workflow

Propose changes under `openspec/changes/`, write acceptance scenarios, implement and verify them, then archive the change so it updates the active specs.

```sh
npx --yes --package=@fission-ai/openspec@2.3.0 openspec validate --all --strict
```
