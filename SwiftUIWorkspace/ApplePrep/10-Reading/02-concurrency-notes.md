# Concurrency — spoken answers

Two minutes each, out loud, no notes.

## "Explain the difference between GCD and Swift concurrency."

GCD is queues and blocks: you choose a queue, and ordering is a property of the
queue. Swift concurrency is tasks and isolation: you express dependencies with
`await`, and the compiler checks what can cross an isolation boundary. GCD does
not know when your work finishes, so cancellation and errors are manual.
Structured concurrency ties a child's lifetime to its parent, propagates
cancellation, and makes errors ordinary `throws`.

I still use GCD for barriers and for fine-grained QoS, and for callback-based
APIs that have not been modernised.

## "How do you avoid a data race?"

Name the conflicting accesses first: two threads, at least one writing, no
synchronisation. Then pick the cheapest correct fix:

- Make the state immutable or thread-local. Best.
- Confine it to one serial queue or one actor.
- Lock the smallest critical section.

Then prove it with Thread Sanitizer, not by reading. Wrapping everything in
`DispatchQueue.main.async` "fixes" the crash and moves the work onto the thread
that must stay responsive — that is the follow-up.

## "What can go wrong inside an actor?"

Reentrancy. An actor is atomic per step, not per method. Every `await` is a
suspension point where another task can enter and change the state you just
checked. So a check-then-act across an `await` is a race with extra steps.

Fix by reserving before the suspension point, or by revalidating after it.

## "How does cancellation work?"

Cooperatively. `cancel()` sets a flag; nothing stops by itself. Check
`Task.isCancelled` between units of work, or `try Task.checkCancellation()` in
throwing code. If the work is one long blocking call, cancellation between
items does nothing — hand the token to the API or chunk the work.

## "What is @MainActor?"

An isolation domain, checked at compile time. Callers from outside must `await`;
the body runs on the main actor. It is not a runtime assertion, and it does not
make a synchronous function asynchronous.

## "What is Sendable?"

A marker that a value can cross an isolation boundary safely. Value types with
Sendable members are Sendable; classes need immutable storage or internal
synchronisation. `@unchecked Sendable` is you promising the compiler — say why
you can keep that promise.
