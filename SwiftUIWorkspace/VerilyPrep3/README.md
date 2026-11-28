# Verily iOS Practice Set 3

The additive half of the prep. `VerilyPrep2/` and `verify prep/` are untouched;
this folder covers what they do not: **algorithms, GCD, networking, ARC,
architecture, security, and the one reported mobile-specific screen.**

The gap it fills: every attributable Verily screen from 2025–2026 was a plain
LeetCode-style medium with a deliberately vague prompt. `VerilyPrep2` is six
SwiftUI state drills. Both matter; only one of them was likely to be the first
round.

## Study order

| Day | Folder | Time | Why |
|---|---|---|---|
| 1 | `01-Algorithms` | 2 h | Highest-probability round |
| 2 | `01-Algorithms` + `07-TrieSearch` | 1.5 h | Second pass + the reported mobile screen |
| 3 | `02-GCDAndConcurrency` | 1 h | The only confirmed iOS-specific screen |
| 4 | `03-Networking` | 1 h | The 2024 screen question, verbatim |
| 5 | `04-MemoryAndARC` | 45 min | Asked in every iOS loop |
| 6 | `05-MobileArchitecture` | 1 h | The dedicated architecture round |
| 7 | `06-Security` | 45 min | Regulated health software |
| 8 | `VerilyPrep2/` | 2 h | Timed re-runs of the six exercises |

## Map

```
VerilyPrep3/
├── 00-Index/                 hub screen; run with its #Preview
├── 01-Algorithms/            8 reported problems + warm-up bank
├── 02-GCDAndConcurrency/     queues, barriers, deadlocks, spoken answers
├── 03-Networking/            client, errors, retry, auth, URLProtocol stub
├── 04-MemoryAndARC/          retain cycles + weak/unowned notes
├── 05-MobileArchitecture/    offline-first sync design + skeleton
├── 06-Security/              Keychain, PHI, backgrounding
└── 07-TrieSearch/            the reported 2022 mobile screen
```

Tests live in `SwiftUIWorkspaceTests/VerilyPrepTests/` because `XCTest` cannot
be linked into the app target.

## Running it

- **Previews.** Every runnable file has a `#Preview`. Open the file and resume
  the canvas. This is the lowest-friction path.
- **Index screen.** `00-Index/VerilyPrep3IndexView.swift` has a preview that
  links every runnable drill and every reading topic.
- **Simulator.** No launch argument is wired for this set, so
  `--verily-prep-demo` still opens `VerilyPrep2`. If you want
  `--verily-prep3-demo`, it is a three-line addition to
  `SwiftUIWorkspaceApp.swift` — deliberately not made here so the existing
  files stay untouched.

## Tests

```sh
xcodebuild test \
  -scheme SwiftUIWorkspace \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

The `VerilyPrepTests` folder covers the six `VerilyPrep2` view models plus the
schedule calculator. It is the highest-leverage thing in the set: writing tests
is a named Verily priority, and the 2018 iOS screen was explicitly "unit testing
and GCD".

## Conventions

- Every new type is prefixed `VP3` (or nested inside a `VP3` enum) so it cannot
  collide with the 40+ existing folders in the app target.
- No top-level executable statements. Everything is types, functions, and
  `#Preview`.
- `.md` files are group members only, not compiled.
- All existing files in `VerilyPrep2/`, `verify prep/`, and
  `SwiftUIWorkspaceApp.swift` are byte-identical to before.

## What is deliberately *not* here

- A TCA implementation. The posting lists TCA as a nice-to-have; the concepts
  are covered by `VP3SyncEngine` (single source of truth, unidirectional
  actions) without adding a dependency to the project.
- UIKit↔SwiftUI interop. Worth a paragraph in the platform round, not a whole
  exercise.
- Behavioral answers. Prepare "why Verily" separately; it is the manager round,
  not the screen.
