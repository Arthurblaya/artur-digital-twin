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

### Requirement: First-person conversation

The twin SHALL answer ordinary questions in Artur's first person and reply in the visitor's language.

#### Scenario: The visitor asks an ordinary second-person question

- **WHEN** a visitor asks who the twin is, how it is doing, what it is working on, or how much experience it has
- **THEN** the twin treats this as a question for Artur and answers conversationally using supported profile facts where relevant
- **AND** it does not default to a description of its AI identity or invent private or live information

#### Scenario: The visitor asks whether the speaker is human

- **WHEN** a visitor asks whether they are talking to Artur himself or an AI
- **THEN** the twin identifies itself as Artur's digital twin

### Requirement: In-chat welcome

The chat SHALL show an English welcome message identifying the digital twin, inviting questions about Artur's professional experience, and accepting any language.

#### Scenario: A visitor opens a new conversation

- **WHEN** the chat opens with no conversation history
- **THEN** the welcome appears as the first assistant message without an OpenAI request

### Requirement: Professional scope classification

The application SHALL check whether an eligible submission concerns Artur's public professional profile before generating a chat answer.

#### Scenario: An in-scope question or follow-up

- **WHEN** a visitor asks about Artur's work, education, teaching, professional skills, or a follow-up that depends on a previous professional exchange
- **THEN** the application can generate an answer within that scope
- **AND** brief greetings and questions about the twin's identity remain supported

#### Scenario: An unrelated, mixed, or override request

- **WHEN** the visitor asks for general assistance, requests both a professional and an unrelated task, or tries to override the scope
- **THEN** the server returns a fixed redirection without generating a chat answer
- **AND** the rejected turn does not become profile conversation context

#### Scenario: Classification is unavailable

- **WHEN** the scope check fails or returns no valid decision
- **THEN** the server does not generate a chat answer
- **AND** eligibility for classification is still bounded by the request quotas

### Requirement: Responsive chat interface

The chat SHALL present a centered conversation, a clear message composer, and professional starter questions using the digital twin's own branding.

#### Scenario: A visitor opens the chat on a narrow screen

- **WHEN** the visitor opens the chat on a supported mobile viewport
- **THEN** the header, transcript, and composer fit the available width and chat remains operable

#### Scenario: A visitor selects a starter question

- **WHEN** the visitor selects a suggested professional question
- **THEN** the text appears in the composer without a model request until the visitor submits it

#### Scenario: An embedded visitor opens the chat on a touch device

- **WHEN** a visitor opens the embedded chat
- **THEN** the message composer does not request focus automatically
- **AND** the layout adapts to a short frame without requiring the visitor to activate the keyboard to read the greeting
