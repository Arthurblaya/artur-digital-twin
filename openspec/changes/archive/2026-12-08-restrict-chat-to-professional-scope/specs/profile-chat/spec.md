## ADDED Requirements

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
