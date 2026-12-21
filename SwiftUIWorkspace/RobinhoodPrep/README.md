# Robinhood iOS interview prep

**First screen priority — build the visible-row counter from scratch twice.** The recruiter shared a previous candidate’s exercise. Use it as a rehearsal, since the actual prompt may change. The [original SwiftUI plan](https://chatgpt.com/share/6b22bb04-cff0-83ea-91c6-969f646776bf) covers broader practice.

## Before the first screen

- [ ] **Session 1** — Build [Part 1](01-VisibilityTimer/README.md). Get tenths and scrolling right before adding tap gestures.
- [ ] **Session 2** — Extend it with [Part 2 and the bonus](02-AdvancedTimer/README.md). Test manual pause before touching the dot.
- [ ] **Dress rehearsal** — Start from a blank view. Use only the interview tools, close notes and AI assistants, and explain decisions aloud. Repeat the hardest step after the run.

If you have one hour, do the dress rehearsal. These are practice targets. Confirm the actual time limit with the interviewer.

| Minutes | Working result |
|---|---|
| 0–5 | Clarify partial visibility, supported iOS version and whether dots may blink together. |
| 5–25 | Scrollable list. Each number starts at 0.0, advances by 0.1 every 100 ms while visible and resumes where it stopped. |
| 25–40 | Tap anywhere in a row to pause it. Gray text and the frozen value survive scrolling. Tap again to resume. |
| 40–45 | Scroll a paused and a running row offscreen together. Bring them back and demonstrate the difference. |
| 45–55 | Add the blinking red dot on the left. Hide it while paused. Keep the blink rhythm independent of visibility. |
| 55–60 | Retest rapid scrolling and repeated taps. Explain where row state lives and how you avoid drift. |

**Interview day** — Join at least five minutes early. Follow the recruiter’s instructions to avoid AI and third-party apps, keep your attention on the screen and use only the tools the interviewer permits.

## Start here

Open SwiftUIWorkspace.xcodeproj and select the SwiftUIWorkspace scheme with an iOS 18+ iPhone simulator. Open a day's Practice.swift file, show Canvas (Option-Command-Return) and resume the interactive preview. Each starter intentionally shows a placeholder. Work in that file, then open the matching Solution.swift preview to compare. No app edits, credentials or network required. To run the practice app in the simulator, add the `--robinhood-prep-demo` launch argument to the scheme's Run action.

## Exercise library

- [ ] [Day 1 · Visibility timer](01-VisibilityTimer/README.md) — Part 1 · tenths and scrolling
- [ ] [Day 2 · Advanced timer](02-AdvancedTimer/README.md) — Part 2 · persistent pause and blinking dot
- [ ] [Day 3 · Card carousel](03-CardCarousel/README.md) — paging and cancellation
- [ ] [Day 4 · Order queue](04-OrderQueue/README.md) — actors, ordering and retries
- [ ] [Day 5 · Stock watchlist](05-StockWatchlist/README.md) — decoding, search and refresh
- [ ] [Day 6 · Mock technical screen](06-MockTechnicalScreen/README.md) — timed UI build
- [ ] [Day 7 · Mock project](07-MockProject/README.md) — timed async build
- [ ] [Practice app · Bar chart carousel](08-ChartAndCarousel/README.md) — one 45–60 minute UI exercise

## Broader practice

Save exercises 3–7 for after the timer rehearsal. For asynchronous coding, pair the order queue with the mock project. For UI variety, pair the carousel with the mock technical screen. Keep the mock prompts closed until you start. Allow 10 minutes for review, 60 for coding and 20 for comparison.

## Review checklist

- [ ] Explain when to use @State, @Binding, @Observable and @Environment.
- [ ] Keep stable ForEach IDs when filtering, sorting or recycling rows.
- [ ] Explain how .task(id:) cancellation differs from launching an unstructured Task.
- [ ] Check scenePhase, timer drift and duplicate work after reappearing.
- [ ] Identify actor reentrancy across await and protect UI updates on MainActor.
- [ ] Check closures for retain cycles and avoid publishing stale responses.

## Broader practice goals

- [ ] Complete both mocks in 60 minutes each without looking at the solutions.
- [ ] Explain time and space costs, one rejected approach and one remaining limitation.
- [ ] Demonstrate an edge case and write a repeatable test. Run RobinhoodPrepTests in the Test navigator for examples.
- [ ] Rebuild the hardest exercise from a fresh starter. Record your time and the bug you would check first next time.
