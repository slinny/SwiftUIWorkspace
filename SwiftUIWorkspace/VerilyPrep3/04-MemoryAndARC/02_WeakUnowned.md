# 02 — `weak`, `unowned`, and ARC

## The 20-second answer

> ARC counts strong references at compile time and releases an object when the
> count hits zero. A retain cycle is two objects strongly referencing each
> other, so neither count ever reaches zero. `weak` makes a reference
> non-owning and auto-nils it when the object dies. `unowned` is also
> non-owning but does not nil — it traps if you touch it after the object is
> gone. Use `weak` for delegates and closures stored on `self`; use `unowned`
> only when the lifetime relationship is guaranteed, such as a child pointing
> at its parent.

## Decision table

| Situation | Capture | Why |
|---|---|---|
| Closure stored on `self` | `[weak self]` | `self` owns the closure, closure owns `self` |
| Delegate property | `weak var delegate` | The delegate usually owns the delegator |
| `Timer` / `DispatchSourceTimer` | `[weak self]`, invalidate on disappear | The run loop owns the timer |
| Long `Task` | `[weak self]` | `deinit` does not cancel a detached task |
| Child → parent | `unowned` | Parent outlives child by construction |
| Closure must finish its work | strong | Keeping `self` alive is the correct behaviour |

## `weak` vs `unowned`

- `weak` is always `Optional` and becomes `nil` automatically. Slight overhead:
  the runtime keeps a side table.
- `unowned` is non-optional and faster. It is a **crash** if the referent is
  gone — not a nil. Never use it for anything whose lifetime you do not
  control.

The interview trap: "would you use `unowned` here?" The safe answer is
"`weak` unless I can prove the lifetime, and I would rather pay the optional
check than ship a crash."

## Where cycles actually come from in iOS

1. **View model → closure → view model.** The classic. Especially with
   `onCompletion` / `onSuccess` callbacks stored as properties.
2. **Delegate without `weak`.** `UITableViewDataSource` is `weak` for exactly
   this reason.
3. **`Timer` with a block.** `Timer.scheduledTimer` retains its target/block;
   the run loop retains the timer. `deinit` never runs, so `invalidate` in
   `deinit` never helps.
4. **`NotificationCenter.addObserver(forName:object:queue:using:)`.** The
   returned token must be removed, or the block keeps its captures alive.
5. **`DispatchSourceTimer` and `CADisplayLink`.** Same shape as `Timer`.
6. **Combine `sink` without `[weak self]`.** The subscription lives in
   `self.cancellables`, so `self` → subscription → `self`.
7. **Parent/child coordinator pairs** where both hold each other strongly.

## How to find a leak

1. **Memory graph** in Xcode (Debug → Memory Graph). Look for the purple
   "leak" badge and read the retain path.
2. **Instruments → Leaks**, and the Allocations "persistent" count. Run the
   flow ten times; a flat line is the goal.
3. **`deinit` breakpoint** on the suspect class. If it never hits after the
   screen is dismissed, you have a cycle.
4. **`weak` probe in a unit test.** Create the object in a scope, nil it, and
   assert the deinit probe fired. That is what `VP3ARCDrills` does.

## The SwiftUI-specific trap

`@StateObject` / `@State` view models live as long as the view identity. If the
view model starts a `Task` in `init` or holds a closure that captures the view,
the view model can outlive the screen. Use `.task { }` (cancelled on disappear)
rather than `Task { }` in `onAppear`, and capture `[weak self]` for anything
that can outlive the view.

## Follow-ups they ask

- "What is a strong reference cycle in a closure?" → answer with the stored
  property example above.
- "Why does `[weak self]` sometimes still leak?" → because something else
  retains the closure, or the cycle is elsewhere. `weak` only fixes the edge
  you annotated.
- "What does `unowned(safe)` do?" → it is the debug-only checked variant; in
  release it is unchecked. Do not rely on it.
- "How do you break a cycle you cannot see?" → Memory Graph, then read the
  retain path, then decide which edge to weaken.
