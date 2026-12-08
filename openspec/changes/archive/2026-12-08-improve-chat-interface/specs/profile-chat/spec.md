## ADDED Requirements

### Requirement: Responsive chat interface

The chat SHALL present a centered conversation, a clear message composer, and professional starter questions using the digital twin's own branding.

#### Scenario: A visitor opens the chat on a narrow screen

- **WHEN** the visitor opens the chat on a supported mobile viewport
- **THEN** the header, transcript, and composer fit the available width and chat remains operable

#### Scenario: A visitor selects a starter question

- **WHEN** the visitor selects a suggested professional question
- **THEN** the text appears in the composer without a model request until the visitor submits it
