# 04 — Networking

Three drills. All of them are about what happens when the request fails, which
is where the round is scored.

| File | Naive version | What the round wants |
|---|---|---|
| `12_TypedErrorsPractice` | forwards `NSError` | an enum the caller can switch on, plus retryability |
| `13_RetryBackoffPractice` | retries immediately, forever | exponential backoff, cap, only idempotent requests |
| `14_TokenRefreshPractice` | refresh per 401 | single-flight refresh, then replay |

`14` is the one that separates candidates: five concurrent 401s must produce
one refresh. The actor version is in the solution; the pre-async version is a
serial queue plus an array of completions.
