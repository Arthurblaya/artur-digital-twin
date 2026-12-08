## Context

The public chatbot already validates requests, applies per-IP and daily quotas, and uses a versioned professional profile.

## Decisions

- Use GPT-6 Luna with a strict JSON schema to classify relevance. Moderation categories do not express professional relevance.
- Count an eligible attempt against the existing quotas before classification. Set a small classifier output cap. Reject unrelated and mixed-scope requests with fixed text instead of generating an answer.
- Give the classifier brief, recent accepted conversation context only to resolve references. Exclude rejected turns from subsequent profile requests.
- Allow brief greetings and twin identity questions. Fail closed if classification cannot produce a valid decision. Reinforce the same scope in the answer prompt.
