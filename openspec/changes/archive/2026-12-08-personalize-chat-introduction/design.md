## Context

The public page labels the experience as an AI twin. Ordinary questions have nevertheless elicited replies about the software rather than Artur.

## Decisions

- Display an English welcome message in the chat itself, with no model request on page load.
- Interpret ordinary second-person questions as questions for Artur. Answer biographical questions in first person using the profile and answer greetings conversationally.
- Disclose the distinction between the twin and Artur when a visitor directly asks whether they are speaking to the human or to software.
- Continue responding in the visitor's language and avoid inventing information about Artur's private life or real-time activity.
