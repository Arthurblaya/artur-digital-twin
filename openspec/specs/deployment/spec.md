# Deployment Specification

## Purpose

Define the local and production topologies and the steps needed to reproduce them from versioned configuration.

## Requirements

### Requirement: Versioned deployment configuration

The repository SHALL define the application and monitoring services in `compose.yaml`, hold chat settings in `config.toml`, and provide proxy routes and includes under `deploy/`.

#### Scenario: The chat runs locally without analytics

- **WHEN** an operator sets `OPENAI_API_KEY` in a local `.env` and runs the standalone image on host loopback
- **THEN** the chat is available locally without PostgreSQL or Grafana

#### Scenario: The production stack starts

- **WHEN** the deployment joins `artur-blaya-public-network` and the HTTPS routes are installed
- **THEN** Gradio serves the profile chatbot and Grafana serves the external traffic dashboard

#### Scenario: The services restart

- **WHEN** the stack is restarted with its named volumes
- **THEN** the daily generation quota, analytics database, and Grafana state persist

## Local execution

Copy `.env.example` to `.env` and set `OPENAI_API_KEY`.

```sh
docker build -t artur-digital-twin .
docker run --rm --env-file .env -p 127.0.0.1:7860:7860 artur-digital-twin
```

The chat listens at `http://127.0.0.1:7860/`.

## Production activation

1. Set the OpenAI key and the four independent database and Grafana passwords listed in `.env.example` on the server.
2. Run `docker compose up -d --build --wait`. The external network `artur-blaya-public-network` must exist.
3. Load `GRAFANA_ADMIN_PASSWORD` into the deployment shell and run `python3 monitoring/publish.py` on the host. This enables external sharing through Grafana's loopback admin endpoint.
4. Apply `deploy/sites.conf.example` and its matching includes to the reverse proxy. Configure DNS and HTTPS for both hostnames.

PostgreSQL initializes roles and schema on an empty data volume. Keep the initialized volume across application updates. Updating an environment variable alone does not rotate existing PostgreSQL credentials.

## Specification validation

```sh
npx --yes --package=@fission-ai/openspec@2.3.0 openspec validate --all --strict
```
