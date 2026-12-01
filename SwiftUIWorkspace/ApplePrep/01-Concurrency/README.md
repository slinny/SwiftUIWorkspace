# 01 — Concurrency

Four drills, in the order they get asked.

| File | The bug | The follow-up |
|---|---|---|
| `01_DataRacePractice` | Unsynchronised `+=` from eight threads | "Your fix serialises everything. What's the cost?" |
| `02_DeadlockPractice` | `queue.sync` from the same serial queue | "Would a concurrent queue fix it? What breaks?" |
| `03_ActorReentrancyPractice` | Check, `await`, then mutate | "Where exactly is the suspension point?" |
| `04_CancellationPractice` | Loop ignores `Task.isCancelled` | "What if the work is one long blocking call?" |

Run the previews, then run `APConcurrencyTests`. The deadlock test is the one
that matters: the commented starter would hang if you pasted it back in; the
solution returns in microseconds.

Spoken answers for the "explain it out loud" version are in
`../10-Reading/02-concurrency-notes.md`.
