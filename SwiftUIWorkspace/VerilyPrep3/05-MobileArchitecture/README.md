# 05 — Mobile architecture: offline-first sync for a clinical trial

This is the whiteboard round. You are not expected to write the whole thing.
You are expected to draw boxes, name the failure modes, and state the
trade-offs.

## The prompt to expect

> "We have a patient-facing app for a clinical trial. Participants record
> symptoms and medication adherence, sometimes with no connectivity. The study
> team needs the data within the hour. Design the client architecture."

## The answer, in four layers

```
┌──────────────────────────────────────────────────────────┐
│  SwiftUI views                                           │
│  observe view models, never touch the network or disk    │
└───────────────────────────┬──────────────────────────────┘
                            │
┌───────────────────────────▼──────────────────────────────┐
│  Domain / use cases                                      │
│  RecordSymptom, SubmitSurvey, RefreshTimeline            │
│  pure Swift, no UIKit, fully unit-testable               │
└───────────────────────────┬──────────────────────────────┘
                            │
┌───────────────────────────▼──────────────────────────────┐
│  Repositories (the only seam that knows about storage)   │
│  LocalStore (SQLite/SwiftData)  +  RemoteAPI             │
└───────────────────────────┬──────────────────────────────┘
                            │
┌───────────────────────────▼──────────────────────────────┐
│  Sync engine                                             │
│  durable outbound queue · idempotency · backoff ·        │
│  conflict policy · background scheduling                 │
└──────────────────────────────────────────────────────────┘
```

## The five decisions they will grade

### 1. Write locally first, always

Every mutation writes to the local store and the outbound queue in **one
transaction**, then returns success to the UI. The network is a background
concern. This is what makes the app work on a plane and in a basement.

The failure to name: if you write to the queue and the local store separately,
a crash between them loses or duplicates data. One transaction.

### 2. Idempotency, not "exactly once"

Exactly-once delivery is not achievable over an unreliable network. What is
achievable is **at-least-once delivery with idempotent processing**.

Every record carries a client-generated `idempotencyKey`. The server stores it
and returns the original result for a repeat. Retrying is then safe.

### 3. Conflict resolution is a policy, not a guess

| Data | Policy | Why |
|---|---|---|
| Participant-entered symptoms | Append-only, no conflict | Each entry is a new fact |
| Profile fields | Last write wins with a version check | Low stakes, simple |
| Medication adherence | Manual merge or server wins | Losing a dose log is a data-integrity issue |
| Derived/aggregate fields | Server wins | The client cannot compute them |

Never use blind last-write-wins for clinical data without saying so out loud.
An interviewer who works in health will push on this.

### 4. Bounded retry with a terminal state

- Exponential backoff with jitter.
- Cap attempts (e.g. 5) and cap total age (e.g. 24 h).
- A record that keeps failing moves to a **dead-letter** state, visible to the
  user and to telemetry. It does not block the queue.
- Pause when the app is backgrounded; resume on foreground or via
  `BGProcessingTask`.

### 5. Background execution is best-effort

`BGAppRefreshTask` is not guaranteed. Design so that the data is safe locally
even if sync never runs. The user can always trigger a manual sync.

## Failure modes to name unprompted

1. **Lost response after a successful upload.** Idempotency key makes the retry
   a no-op.
2. **Two devices editing one record.** Version/ETag, 409, policy decides.
3. **Clock skew.** Do not trust device time for ordering. Use server-assigned
   sequence numbers or versions.
4. **Schema migration.** Version the payload. Migrate on read, not in place.
5. **Token expiry during a batch.** Single-flight refresh; the batch resumes.
6. **Partial batch failure.** Per-record result, not per-batch.
7. **Logout with pending records.** Either flush before logout or scope the
   queue per user and discard on account switch — decide and say which.
8. **Storage full.** Surface it. Do not silently drop records.

## Security and compliance, in one breath

PHI at rest is encrypted by the OS data-protection class. Tokens live in the
Keychain. Logs contain IDs, never payloads. The app blurs its snapshot when
backgrounded. Audit events are append-only and server-side. See `06-Security`.

## What to draw first

Draw the four layers, then the queue, then the arrow from the queue to the
server with the idempotency key on it. That single arrow is the whole answer.

## The 60-second version

> Writes go to the local store and a durable outbound queue in one transaction,
> so the UI never waits on the network. The queue uploads with a stable
> idempotency key, exponential backoff with jitter, and a capped attempt count;
> poison records go to a dead-letter state instead of blocking the queue.
> Conflicts are resolved by an explicit per-field policy — append-only for
> symptom entries, versioned last-write-wins for profile fields, server-wins
> for derived data. Tokens are in the Keychain, logs are redacted, and the app
> assumes background sync may never run, so local durability is the guarantee.
