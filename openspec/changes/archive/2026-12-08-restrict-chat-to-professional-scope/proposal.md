## Why

Keep the public twin focused on Artur's professional profile and prevent it from operating as a general-purpose chatbot.

## What Changes

- Classify each eligible submission before generating a profile answer.
- Return a fixed redirection for unrelated or mixed-scope requests.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `profile-chat`: Professional topic classification and rejection.

## Impact

Eligible messages make one short structured OpenAI request before an optional generation.
