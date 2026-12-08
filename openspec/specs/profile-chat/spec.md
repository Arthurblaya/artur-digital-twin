# profile-chat Specification

## Purpose

Let visitors explore Artur Blaya’s public professional profile in a chat with predictable API usage.

## Requirements

### Requirement: Professional profile chat

The application SHALL present itself as an AI representation of Artur Blaya and use the versioned public profile as the source for personal and professional facts.

#### Scenario: An answer is supported by the profile

- **WHEN** a visitor asks about Artur's professional experience
- **THEN** the chatbot answers using facts in the public profile and can use prior messages in the current session

#### Scenario: An answer is missing from the profile

- **WHEN** the visitor asks for a personal or professional fact unavailable in the public profile
- **THEN** the chatbot says the information is unavailable

### Requirement: Bounded model requests

The application SHALL enforce configurable limits per IP, per UTC day across the app, and per model request.

#### Scenario: An IP or the daily quota reaches its limit

- **WHEN** the visitor's IP exceeds its message allowance or the daily generation-attempt quota is exhausted
- **THEN** the app explains the limit without sending a generation request

#### Scenario: An input would exceed the token limit

- **WHEN** the prepared input exceeds the configured token cap
- **THEN** the app drops oldest turns first and requests a shorter message if the fixed context and current question still exceed the cap

### Requirement: Server-side deployment configuration

The application SHALL read versioned settings and load the API key only from the server environment.

#### Scenario: The application is deployed

- **WHEN** the container is configured behind the existing reverse proxy
- **THEN** HTTPS routes to Gradio and the browser receives neither the server key nor other sessions' histories

### Requirement: Configurable chat behavior and resource limits

The application SHALL read the model, message size, retained history, token budgets, and usage quotas from `config.toml` and biographical facts from `profile.md`.

#### Scenario: Default limits apply

- **WHEN** the application runs with the default configuration
- **THEN** it uses GPT-6 Luna with reasoning disabled and allows five submissions per minute per IP and 200 generation attempts per UTC day
- **AND** it checks the input tokens before generation and enforces the output token limit in the OpenAI request

#### Scenario: A visitor requests an external action

- **WHEN** a visitor asks the chat to browse or run an action
- **THEN** the application has no tools to perform it and can continue answering from the public profile
