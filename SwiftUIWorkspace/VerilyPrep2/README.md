# Verily iOS Practice Set 2

Six self-contained SwiftUI exercises modeled on the mobile-flavored first-round
screen described in the Verily candidate guide: state management, async/await,
view-model logic, data transformation, and edge cases in a healthcare context.

Every exercise file contains:

- a prompt and requirements at the top,
- a working reference solution,
- at least one SwiftUI view with a `#Preview`,
- follow-up questions and test ideas.

The folder is part of the **SwiftUIWorkspace** app target.

## Getting started

- Open `SwiftUIWorkspace.xcodeproj` and browse to **SwiftUIWorkspace →
  VerilyPrep2** in the Project navigator.
- Open any exercise and resume its preview from the Canvas.
- To run the full set in the simulator, add `--verily-prep-demo` under
  **Product → Scheme → Edit Scheme → Run → Arguments Passed On Launch**, then
  run the app. The index screen links to every exercise.

## Exercises

| # | File | Focus | Suggested time |
|---|------|-------|----------------|
| 1 | `HeartRateMonitorPractice.swift` | `AsyncStream`, task lifecycle, rolling window | 25–30 min |
| 2 | `MedicationSearchPractice.swift` | Debounce, cancellation, stale-response safety | 25–30 min |
| 3 | `LabResultsPaginationPractice.swift` | Cursor pagination, de-duplication, retry | 25–30 min |
| 4 | `TrialEnrollmentFormPractice.swift` | Form validation, async submit, double-tap guard | 25–30 min |
| 5 | `DeviceSyncPractice.swift` | Stale-while-revalidate cache, offline behavior | 25–30 min |
| 6 | `MedicationSchedulePractice.swift` | Calendar math, sorting, midnight rollover | 20–25 min |

## How to practice

Each file is a worked example, not a fill-in-the-blank. To simulate the
interview:

1. Set a 25-minute timer.
2. Read only the prompt and requirements.
3. Hide everything from `// MARK: - View model` downward and rebuild it from
   scratch in a new file or a scratch playground.
4. Narrate out loud the whole time: assumptions, state shape, failure modes,
   and why you chose each API.
5. When the timer ends, compare with the reference solution and write down the
   differences.
6. Spend 5 minutes describing the unit tests you would write.

If you finish early, add one requirement from the follow-up list and implement
it.

## What the interviewer is listening for

- **Clarifying questions before code.** Ask about empty results, retries,
  cancellation, and whether cached data is acceptable.
- **A small, explicit state model.** Prefer a single enum over several
  booleans that can contradict each other.
- **Cancellation and task identity.** A stale response must never overwrite a
  newer one, and a screen must not leave a task running after it disappears.
- **Failure paths as first-class states.** Error, empty, retry, and offline are
  part of the feature, not an afterthought.
- **Readable concurrency.** Inject dependencies, keep the view model on the main
  actor, and keep side effects at the edges.
- **Testability.** Explain how you would inject a fake clock, a fake stream, or
  a fake paginated API without hitting the network.

## Test plans to rehearse

### 1. Heart rate stream

- Initial state is `.idle`.
- `startMonitoring()` transitions to `.monitoring`.
- A second `startMonitoring()` does not create a second consumer.
- Readings are capped at `windowSize`; the average uses only the window.
- Cancelling stops updates and returns to `.idle`.
- A stream that finishes naturally produces `.disconnected`.

### 2. Medication search

- An empty query never calls the client.
- Typing three characters quickly results in one request after the debounce.
- An older, slower response cannot replace a newer one.
- An empty result set shows `.empty`, not `.results([])`.
- A thrown error shows `.failed`, and retry calls the client immediately.

### 3. Lab results pagination

- The first page loads once, even if `.task` runs again.
- Scrolling to the last row requests the next cursor exactly once.
- Duplicate IDs are filtered before appending.
- A failed page keeps existing rows and can be retried.
- A failed pull-to-refresh does not blank the list.
- The last page sets `hasMore` to false and stops requests.

### 4. Trial enrollment

- Invalid name, email, and age each produce a field error after submit.
- No request is made while the form is invalid.
- Two rapid taps produce one request.
- A failed request shows an error and allows a retry.
- A successful request shows the confirmation screen.

### 5. Device sync

- Cached readings appear before the network request finishes.
- A successful refresh replaces the rows and clears the cached badge.
- A failed refresh keeps cached rows and shows a non-blocking message.
- Concurrent refreshes start only one request.
- The stale flag flips at the 15-minute boundary (inject the clock).

### 6. Medication schedule

- The earliest upcoming dose wins across all medications.
- A dose earlier today rolls to tomorrow.
- A medication with no times is ignored.
- An empty medication list returns `nil`.
- DST and time-zone changes are handled by `Calendar`, not by adding
  `86_400` seconds.

## Common pitfalls to avoid

- Comparing `state != .loading` to prevent duplicate work when a task-based
  guard is clearer.
- Forgetting `try Task.checkCancellation()` after an `await`.
- Letting a cancelled task write to shared state.
- Clearing visible data as soon as a refresh starts.
- Using `results.count` as a cursor instead of the server's opaque cursor.
- Disabling a submit button without explaining why the form is invalid.
- Doing date arithmetic with raw seconds instead of `Calendar`.
- Keeping secrets, tokens, or PHI in preview fixtures or logs.

## If you only have one hour

Do exercises 2 and 3, then read the follow-ups for 1 and 5. Those two cover the
most common live-coding themes: cancellation and pagination. Finish by
explaining the test plan for each out loud.

## A note on algorithm rounds

Some Verily interviewers still ask a LeetCode-style medium/hard question. This
set targets the mobile-flavored screen described in the Verily guide. Pair it
with a short warm-up on arrays, strings, hash maps, and two-pointers so you are
ready if the session leans algorithmic.
