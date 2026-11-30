# Memory and ARC — spoken answers

## "Explain strong, weak, and unowned."

ARC releases an object when its strong reference count reaches zero.

- `strong` is the default and keeps the object alive.
- `weak` does not keep it alive, must be optional, and becomes `nil`.
- `unowned` does not keep it alive, is not optional, and traps if the object is
  gone. It is a promise that the target outlives the reference.

The classic cycle is two objects holding each other strongly, or an object
holding a closure that captures `self`. A delegate is the same shape with a
protocol in the middle.

## "weak or unowned?"

Use `unowned` when the child cannot outlive the parent — a node inside a tree,
an index inside a collection. Use `weak` for back-references that can outlive
their target: delegates, parent pointers, callbacks stored past the owner's
life. If you are unsure, `weak`. A nil check is cheaper than a crash.

## "When would you deliberately capture self strongly?"

When the closure and the object have the same lifetime, and the closure cannot
outlive the object. A stored transform called only while the object is alive is
fine. Blanket `[weak self]` is a habit, not an answer; the interviewer can tell.

## "How do you find a leak?"

1. Reproduce a repeatable navigation loop in the simulator.
2. Memory Graph: look for the object, read the reference path.
3. Instruments Leaks / Allocations: growth over the loop.
4. For closures and delegates, a unit test with a `weak` reference that must be
   nil after the scope. That is the regression test.

## "Why does `deinit` never run for my view controller?"

Almost always because something retained it: a repeating timer with a target, a
closure stored on a singleton, a delegate declared `strong`, or a notification
observer that was never removed. `deinit` is the symptom, not the fix — and if
the timer retains you, `deinit` is precisely what cannot run.

## Follow-up worth pre-loading

"Why is `unowned` faster?" It avoids the side table that `weak` needs. The
performance difference is real and almost never the reason to choose it.
