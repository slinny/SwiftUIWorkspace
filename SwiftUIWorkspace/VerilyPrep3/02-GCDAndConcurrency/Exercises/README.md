# GCD exercises

Two files, four drills. The spoken answers are in
`02-GCDAndConcurrency/03_SpokenAnswers.md`; the reference implementations are
in the parent folder.

## Protocol

1. **10 minutes per drill.** Do not open the reference first.
2. **Say the answer out loud before you type.** The interview is verbal.
3. **Implement in the exercise file**, then compare with the reference.
4. **Name the deadlock** your implementation avoids, and why.

## Self-check rubric

- [ ] Serial queue: I can explain why the output order is guaranteed.
- [ ] Concurrent queue: I do *not* assert on completion order.
- [ ] `DispatchGroup`: every `enter()` has a matching `leave()` on every path.
- [ ] Barrier: reads run in parallel, writes are exclusive, no torn read.
- [ ] `NSLock`: every `lock()` is paired with an `unlock()` via `defer`.
- [ ] Actor: I can say why every access is a suspension point.
- [ ] I can name the three deadlock shapes without notes.

## Files

| Exercise | Reference |
|---|---|
| `01_DispatchQueueExercise.swift` | `../01_DispatchQueueDrills.swift` |
| `02_BarrierAndLocksExercise.swift` | `../02_BarrierAndLocks.swift` |

The stubs `fatalError` on purpose. Nothing in the app or the tests calls them,
so they are safe placeholders that still type-check.
