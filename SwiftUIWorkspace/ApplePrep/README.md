# ApplePrep — iOS programming drills

A practice set for Apple **iOS / Swift** loops, built from public candidate
reports rather than from a generic question bank.

The set is deliberately **not** an algorithms set. Two independent reports say
Apple's iOS technical rounds are mostly *find and fix the bug* or *extend this
app*, and one recruiter told a candidate the first round would be "a real-world
problem in Xcode, not LeetCode" (`data/sources.md` has the quotes and the
probe results). So the drills are concurrency, memory, SwiftUI/UIKit behaviour,
networking, architecture, testing, and practical rounds.

## Every drill comes in two files

```
01-Concurrency/01_DataRacePractice.swift
01-Concurrency/Solutions/01_DataRaceSolution.swift
```

- **Practice** — the prompt, the broken starter inside a
  `/* starter code with error … */` block, and a compiling stub you replace.
  The starter is kept as a comment so the project always builds and previews
  stay alive. Drill 01 also keeps its working implementation and live demo in
  the same file, so the index only names a view and never a drill signature.
- **Solution** — the reference fix, the trade-offs, and the follow-up an
  interviewer is likely to ask.

Solutions live in a `Solutions/` subfolder so they are not sitting next to the
practice file in the navigator. Both are compiled; the tests target the
solution type. To check yourself, swap `AP01DataRaceSolution` for
`AP01DataRacePractice` in the matching test.

## Map

```
ApplePrep/
├── 00-Index/            hub screen, run with its #Preview
├── data/                ios-questions.json + sources.md
├── 01-Concurrency/      4 drills: data race, deadlock, actor reentrancy, cancellation
├── 02-MemoryARC/        4 drills: closure, delegate, timer, unowned
├── 03-SwiftUIUIKit/     3 drills: state ownership, list identity, main-actor UI
├── 04-Networking/       3 drills: typed errors, backoff, single-flight refresh
├── 05-Architecture/     2 drills: testable view model, idempotent sync
├── 06-Testing/          2 drills: async test, flaky test
├── 07-DebuggingPerf/    1 drill: launch fan-out
├── 08-PracticalRounds/  2 drills: 30-minute screen, find-the-bug
├── 09-Behavioral/       reported questions + STAR scaffolds
└── 10-Reading/          spoken answers and the round map
```

Tests: `SwiftUIWorkspaceTests/ApplePrepTests/`.

## Study order

| Day | What | Why |
|---|---|---|
| 1 | `01-Concurrency` | The most-reported round. Do all four, timed. |
| 2 | `02-MemoryARC` | Guaranteed follow-ups; cheap to get right. |
| 3 | `08-PracticalRounds/20` | 30-minute timer, canvas closed for ten minutes. |
| 4 | `03-SwiftUIUIKit` + `04-Networking` | The "iOS domain" round. |
| 5 | `08-PracticalRounds/21` + `06-Testing` | Debugging and tests are graded together. |
| 6 | `05-Architecture` + `07-DebuggingPerf` | Senior/lead differentiators. |
| 7 | `09-Behavioral` out loud | Three short behavioral calls are reported, not one. |

## Source honesty

Every entry in `data/ios-questions.json` carries a tier:

- `direct_report` — a candidate said it.
- `snippet_only` — only a search excerpt was reachable.
- `secondary` — a guide reports it, citing candidates.
- `non_attributed` — a common iOS topic with no Apple link.

Glassdoor blocks this machine outright (Cloudflare "Humans only"), and Reddit
blocks it too. No challenge was solved, no proxy renderer used, and nothing was
read from behind a login. Those limits are recorded in `data/sources.md`
instead of being papered over.

## Conventions

- Every type is prefixed `AP` so it cannot collide with the 40+ existing folders.
- No top-level executable statements. Types, functions, and `#Preview` only.
- Practice files keep the broken starter inside a
  `/* starter code with error */` block and expose a compiling stub, so the
  app target and previews build with no errors.
- `.md` files are group members, not compiled.
- UI identity cannot be asserted directly in XCTest, so those drills expose the
  ownership decision as a function and the view is preview-verified.

## What is deliberately not here

- **Algorithm drills.** Reported as team-dependent and absent from the
  Wallet-team loop. `data/ios-questions.json` logs the DSA questions that did
  appear so you know they exist.
- **Combine and TCA deep dives.** Worth a paragraph each; not a whole drill.
- **A launch argument.** `00-Index/APIndexView.swift` runs from its `#Preview`,
  the same way `VerilyPrep3` does.
- **Take-home projects.** Different skill; the practical rounds cover the
  in-room version.
