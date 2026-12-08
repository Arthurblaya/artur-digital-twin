# Artur Digital Twin

A Gradio chatbot that answers questions about Artur Blaya from his public professional profile. A single Python process serves the UI and calls the OpenAI Responses API.

## Run locally with Docker

Copy `.env.example` to `.env` and set `OPENAI_API_KEY` to a new project key. The file is ignored by Git and excluded from the build context.

```sh
docker build -t artur-digital-twin .
docker run --rm --env-file .env -p 127.0.0.1:7860:7860 artur-digital-twin
```

Open [the local chat](http://127.0.0.1:7860).

## Deploy behind the existing proxy

Run `docker compose up -d --build --wait` on the host. Compose uses the existing `artur-blaya-public-network` and publishes no host port. Use the site entry in [deploy/sites.conf.example](deploy/sites.conf.example) and its include [deploy/twin-location.inc](deploy/twin-location.inc) in the reverse-proxy repository. Follow that proxy's DNS and TLS setup for the selected hostname. The proxy must overwrite `X-Real-IP` with the client address. Gradio uses it to count submitted messages.

## Settings and usage

- [config.toml](config.toml) sets the model, token limits, retained conversation turns, and request quotas.
- [profile.md](profile.md) contains the public facts used to answer questions.
- The default limits are five messages per minute per IP and 200 generation attempts per UTC day. An attempt is reserved before the token-count request, including if OpenAI later returns an error.
- The Docker volume preserves the daily count across restarts. Run one app process per volume. Conversation history stays with the current browser session and is not written to the volume.

## OpenSpec

The project uses OpenSpec 2.3.0 without editor-specific files. Run it from the repository root.

```sh
npx --yes --package=@fission-ai/openspec@2.3.0 openspec validate --all --strict
```
