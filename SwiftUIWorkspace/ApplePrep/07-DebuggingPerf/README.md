# 07 — Debugging and performance

| File | Reported question | Drill |
|---|---|---|
| `19_LaunchFanOutPractice` | ten API calls at launch, slow, data rarely changes | make launch cost the slowest call, not the sum |

The full spoken answer, in the order an interviewer wants it:

1. Measure first — launch trace in Instruments, not a guess.
2. Render from cache; refresh in the background.
3. Fan out independent calls; keep real dependencies serial.
4. Defer what first paint does not need.
5. Batch endpoints the backend can combine.
6. Bound concurrency so ten calls are not ten radio wake-ups.

The other reported performance question ("a list stutters when scrolling") is
covered by `03-SwiftUIUIKit/10` for identity and by the checklist in
`../10-Reading/04-performance-notes.md`.
