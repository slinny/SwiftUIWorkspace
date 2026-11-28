# 03 — Networking

The 2024 Verily iOS screen asked, verbatim:

> How would you handle API calls in an iOS application? What role does the
> backend play?

That is a design conversation disguised as a coding question. Answer it in
layers, and name the seam that makes each layer testable.

## The layered answer

| Layer | What it owns | File |
|---|---|---|
| Transport | `URLSession`, timeouts, HTTP status | `01_APIClient.swift` |
| Decoding | `Codable`, key strategy, dates | `01_APIClient.swift` |
| Errors | one domain type, retryability, user copy | `02_ErrorTaxonomy.swift` |
| Resilience | backoff, jitter, `Retry-After` | `03_RetryAndBackoff.swift` |
| Auth | single-flight 401 refresh, Keychain storage | `04_AuthRefresh.swift` |
| Test seam | `URLProtocol` stub, transport stub | `05_FakeURLProtocol.swift` |

## Model answer, 90 seconds

> I put `URLSession` behind a small transport protocol so the client can be
> tested without a network. One API client owns the base URL, headers, encoder,
> and decoder; it returns typed models and throws a single domain error type.
> `URLSession` errors and HTTP status codes are mapped at that boundary, so the
> view never switches on `URLError.Code`. Retry lives in a policy object: only
> idempotent requests, only transient errors, exponential backoff with jitter,
> and `Retry-After` honoured on 429. Auth is a token store actor with
> single-flight refresh — ten concurrent 401s produce one refresh and ten
> retries. Tokens live in the Keychain, not UserDefaults, and the network logger
> redacts the Authorization header.
>
> The backend is the source of truth: identity, authorization, canonical
> records, server-side validation, cursor pagination, idempotency keys for
> mutations, conflict resolution via versions or ETags, and an append-only
> audit trail. The client validates for responsiveness and caches for offline
> use, but it never decides what is correct.

## Questions they will ask next

1. **"The response is 50 MB of JSON. What happens?"**
   It blocks the decode on whatever thread you decode on, spikes memory, and
   the UI stutters. Fix: paginate, decode off the main actor, use
   `JSONDecoder` on a background task, and stream with
   `URLSession.bytes` if the payload is line-delimited.
2. **"The server changes a field name."** Decode into a DTO, not your domain
   model. Keep the mapping in one place. Add a contract test against a fixture.
3. **"The user is offline."** Fail fast with `.offline`, show cached data with a
   badge, and offer manual retry. Do not spin a 30-second timeout.
4. **"How do you test it?"** Stub the transport. Assert method, path, query,
   headers, body, decoded model, and each error case. One `URLProtocol` test
   proves the real `URLSession` wiring.
5. **"Where do you cache?"** `URLCache` for HTTP semantics, a decoded snapshot
   for instant launch, and a per-user scope cleared on logout.

## Common mistakes

- Force-unwrapping the URL.
- `try!` on decode.
- Retrying POSTs without an idempotency key.
- Refreshing the token once per request.
- Logging the full request including `Authorization`.
- Decoding on the main actor "because it's only a small response".
- Treating cancellation as a user-visible error.
