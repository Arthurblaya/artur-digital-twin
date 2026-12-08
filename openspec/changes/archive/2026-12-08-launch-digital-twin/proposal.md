## Why

Give portfolio visitors a conversational way to explore Artur Blaya's public professional experience and projects.

## What Changes

- Add a Gradio chat application backed by the OpenAI Responses API and a versioned public profile.
- Limit message frequency, daily generation attempts, and tokens per request.
- Version application settings and the Docker and reverse-proxy configuration.

## Capabilities

### New Capabilities

- `profile-chat`: A session-based public professional profile chat with bounded API usage.

### Modified Capabilities

None.

## Impact

A single Python container, the Gradio and OpenAI SDK dependencies, a server-side API key, and the existing HTTPS reverse proxy.
