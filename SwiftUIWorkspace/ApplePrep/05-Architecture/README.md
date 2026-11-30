# 05 — Architecture

Two drills, both of which are really about testability under change.

| File | Problem | Fix |
|---|---|---|
| `15_TestableViewModelPractice` | view model news up its client | protocol at the boundary, inject it |
| `16_OfflineSyncPractice` | replay double-applies a queued mutation | last-write-wins per id, plus a server idempotency key |

Expect the follow-up "what if two devices edit offline?" — last-write-wins with
a server timestamp, or a field-level merge. Say which your app can tolerate.

The one architecture round Apple actually reports is client-side design:
on-device state, cache, sync, memory limits, privacy. Not distributed systems.
