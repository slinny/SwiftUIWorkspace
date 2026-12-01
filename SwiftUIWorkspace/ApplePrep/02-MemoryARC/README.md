# 02 — Memory and ARC

The four cycle shapes that actually ship.

| File | Shape | Fix |
|---|---|---|
| `05_ClosureCyclePractice` | owner → closure → owner | `[weak self]` + guard |
| `06_StrongDelegatePractice` | owner → service → delegate → owner | `weak var` on a class-bound protocol |
| `07_TimerCyclePractice` | timer → handler → owner → timer | weak handler + explicit invalidate |
| `08_UnownedCrashPractice` | `unowned` outlives its target | `weak` + optional |

Memory Graph in Xcode is the demo: paste the commented starter back in, run
it, tap the object, and look for the cycle. Tests assert with a `weak`
reference that must be nil after the scope — the only honest check.

The spoken version, including when *not* to use `weak`, is in
`../10-Reading/03-memory-notes.md`.
