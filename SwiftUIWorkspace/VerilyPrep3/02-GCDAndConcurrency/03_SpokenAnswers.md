# Spoken answers — GCD and concurrency

Read these out loud. The interview is verbal; knowing the answer silently is
worth nothing.

## "Explain GCD."

GCD is a pool of system-managed threads with work submitted as blocks to
queues. You never create threads. Queues are either serial (one block at a
time, in order) or concurrent (blocks start in order, finish in any order).
There are five global concurrent queues by QoS, plus the main queue, which is
serial and bound to the main thread. The value is that the runtime decides how
much parallelism the device can sustain, and adjusts thread count for you.

Two things to add that most candidates miss:

- Queues are not threads. A concurrent queue can run several blocks at once,
  but it will not create a thread per block.
- QoS propagates. Work submitted from a `.userInitiated` context inherits it
  unless you override it, and the system uses QoS to decide CPU and I/O
  priority, not just scheduling order.

## "How do you avoid deadlocks?"

Name the three shapes and the fix for each.

1. **`sync` on the current queue.** A block running on a serial queue calls
   `queue.sync`. It waits for the queue to drain, but the queue cannot drain
   until the block returns. Fix: use `async`, or read the value directly if you
   are already isolated to that queue.
2. **`DispatchQueue.main.sync` from the main thread.** The main thread blocks
   waiting for work that only the main thread can run. Fix: `main.async`. If you
   need a return value, restructure to a completion handler or `await`.
3. **Lock ordering.** Two queues or two locks acquired in opposite orders.
   Fix: establish a global lock order, or collapse to one lock/queue.

Then say the practical rule: **never call `sync` from inside a block that is
already on the destination queue**, and prefer `async` unless you genuinely need
the result before continuing.

## "Serial queue vs concurrent queue vs actor?"

- Serial queue: simple mutual exclusion. Reads serialise with writes.
- Concurrent queue + barrier: parallel reads, exclusive writes. Good for caches
  where reads dominate and writes are rare.
- `NSLock`: lowest overhead for a tiny critical section, but you own the
  pairing. A missing `unlock` is a hang.
- Actor: compiler-enforced isolation, but every access is a potential
  suspension point, so it is a poor fit for synchronous hot paths.

In new Swift, default to an actor or the main actor. Reach for a lock only when
profiling shows the actor hop matters.

## "What is priority inversion?"

A high-QoS task blocks on a resource held by a low-QoS task. The scheduler
prefers the high-QoS task but it cannot run, so it waits for the low-QoS work,
which is scheduled at low priority. GCD applies priority boosting to mitigate
this, but the structural fix is to shorten critical sections and avoid sharing
locks across QoS classes.

The canonical iOS example: the main thread (`.userInteractive`) waits on a
lock held by a `.background` import. The UI freezes for as long as the import
holds the lock.

## "How would you move work off the main thread?"

Say what *not* to do first: do not wrap everything in `DispatchQueue.global()`
and hope. Then:

- `async/await` with a non-isolated function, or `Task.detached` when you truly
  want no inherited context.
- `URLSession`'s async API for I/O; it does not block a thread while waiting.
- Return to the main actor explicitly with `@MainActor` or
  `await MainActor.run { }`.

And the trap: `Task { }` created inside a `@MainActor` type inherits the main
actor. It does not move work off the main thread. You need a non-isolated
function or `Task.detached`.

## "How would you test concurrent code?"

- Inject the queue or executor so the test can use a serial test queue.
- Use expectations / `XCTestExpectation` for completion-based APIs, or
  `async` tests with a timeout.
- Assert on invariants, not on ordering, unless the queue is serial.
- For races, run the operation N times and assert the invariant each time; a
  single pass proves little.
- Turn on Thread Sanitizer in the scheme for the test run.

## The 30-second version

> GCD gives me queues, not threads. Serial queues for mutual exclusion,
> concurrent plus barrier for reader-writer, actors when I want the compiler to
> check isolation. Deadlocks come from `sync` on the current queue, `main.sync`
> from main, or inconsistent lock ordering. I avoid them by never blocking on
> the queue I am already on and by keeping critical sections small.
