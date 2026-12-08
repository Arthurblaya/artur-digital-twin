# Security and privacy

## Credentials and network

- Keep OpenAI, PostgreSQL, and Grafana credentials in the server environment. Git and the Docker build context exclude `.env`.
- Nginx terminates HTTPS. Gradio and Grafana are behind the proxy. The Grafana admin port binds to host loopback only. PostgreSQL uses an internal Docker network and publishes no port.
- The public Grafana route exposes an externally shared dashboard with fixed queries. Anonymous Grafana organization access is disabled. The reverse proxy blocks the login and general API routes.
- PostgreSQL grants the chat writer only the reporting function and grants Grafana only the aggregate view. Neither application role can read the private tables.

## Chat behavior and cost

- The bot identifies itself as an AI representation of Artur and is instructed to use the public profile for biographical claims. It has no tools for browsing or executing user instructions.
- Conversation history is session-scoped. The application does not write chat text to its volumes and requests `store=False` for model generation. OpenAI still receives the text needed to count tokens and generate answers.
- The server caps message size, retains a bounded history, checks the complete input token count, and applies the output cap. The chat defaults to five submissions per minute per IP and 200 generation attempts per UTC day. The daily quota survives restarts through a Docker volume.

## Traffic data

- The analytics application stores aggregate counts and keyed, bucket-scoped IP digests. It does not store raw IPs, chat content, or session IDs in PostgreSQL.
- Hourly and daily identities are independent. If the client address is unavailable, the request contributes to the total but not to the unique count. IP digests older than 30 days are removed when recording new traffic. Aggregate rows are retained and the public query shows at most the last 30 days.
- Proxy infrastructure logs are separate from analytics and may include client addresses. Public readers can see only UTC bucket timestamps, total submissions, and estimated distinct clients.
- Database connection and statement timeouts bound analytics failures. The chat continues when a traffic event cannot be saved.
