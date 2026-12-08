## Context

The public chatbot needs one deployment unit, no external database, and a small source of public profile facts.

## Goals / Non-Goals

- Serve Gradio and call OpenAI from one Python process.
- Keep profile facts, model settings, and deployment configuration in the repository.
- Keep chat history scoped to the current session and credentials on the server.
- Exclude accounts, persistent chat history, web browsing, and document retrieval.

## Decisions

- Supply the public profile with each request and set `store=False` on response generation. Use the recent Gradio history instead of an OpenAI conversation ID.
- Apply rate limits in the chat handler before paying for generation. The handler counts messages per IP, while the existing Nginx proxy provides the trusted client address in production.
- Protect the daily counter with a process lock and persist a date and count in a small JSON file on a Docker volume. Run one application process per volume.
- Count the complete model input with the OpenAI SDK. Trim old turns to fit. Enforce the generated-token cap through `max_output_tokens`.

## Risks / Trade-offs

- Exact input counting adds an API round trip. A short history and a message-length cap bound the payload.
- An IP-based quota is shared by visitors on the same connection. The global daily quota still bounds generation attempts across multiple IPs.
- Production requires a fresh API key and a route on the existing proxy.
