# Robinhood iOS interview prep

Seven 90-minute sessions based on the [shared SwiftUI plan](https://chatgpt.com/share/6b22bb04-cff0-83ea-91c6-969f646776bf). These are practice prompts, including two original mocks. Keep days 6 and 7 closed until you start the clock.

## Start here

Open SwiftUIWorkspace.xcodeproj and select the SwiftUIWorkspace scheme with an iOS 18+ iPhone simulator. Open a day's Practice.swift file, show Canvas (Option-Command-Return) and resume the interactive preview. Each starter intentionally shows a placeholder. Work in that file, then open the matching Solution.swift preview to compare. No app edits, credentials or network required.

## Progress

- [ ] [Day 1 · Visibility timer](01-VisibilityTimer/README.md) — identity and scrolling
- [ ] [Day 2 · Advanced timer](02-AdvancedTimer/README.md) — pause, animation and lifecycle
- [ ] [Day 3 · Card carousel](03-CardCarousel/README.md) — paging and cancellation
- [ ] [Day 4 · Order queue](04-OrderQueue/README.md) — actors, ordering and retries
- [ ] [Day 5 · Stock watchlist](05-StockWatchlist/README.md) — decoding, search and refresh
- [ ] [Day 6 · Mock technical screen](06-MockTechnicalScreen/README.md) — timed UI build
- [ ] [Day 7 · Mock project](07-MockProject/README.md) — timed async build

Prioritize the first four sessions if time is tight.

## Daily routine

Spend 10 minutes reviewing APIs, 60 minutes building independently without AI, then 20 minutes debugging and comparing solutions. For mocks, review general concepts before opening the prompt.

| Minutes | Goal |
|---|---|
| 0–5 | Clarify expected behavior and failure cases |
| 5–10 | Sketch the model and state owner |
| 10–30 | Get one working path into Canvas |
| 30–45 | Add follow-ups |
| 45–55 | Test rapid interactions, failure and recovery |
| 55–60 | Clean up and explain one trade-off |

## Review checklist

- [ ] Explain when to use @State, @Binding, @Observable and @Environment.
- [ ] Keep stable ForEach IDs when filtering, sorting or recycling rows.
- [ ] Explain how .task(id:) cancellation differs from launching an unstructured Task.
- [ ] Check scenePhase, timer drift and duplicate work after reappearing.
- [ ] Identify actor reentrancy across await and protect UI updates on MainActor.
- [ ] Check closures for retain cycles and avoid publishing stale responses.

## Ready for the interview?

- [ ] Complete both mocks in 60 minutes each without looking at the solutions.
- [ ] Explain time and space costs, one rejected approach and one remaining limitation.
- [ ] Demonstrate an edge case and write a repeatable test. Run RobinhoodPrepTests in the Test navigator for examples.
- [ ] Rebuild the hardest exercise from a fresh starter. Record your time and the bug you would check first next time.
