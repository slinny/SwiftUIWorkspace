# Part 1 · When is a row visible?

Start with the [basic example](RHRecruiterVisibilityBasicSolution.swift). The list owns the counts so they survive scrolling. Each row adds its ID to a set when it appears and removes it when it disappears. One loop increments the IDs in that set every 100 ms. A set keeps repeated appearances from counting the same row twice.

## Try the edge case

1. Open the live preview. Let the first number reach about 3.0.
2. Scroll until just a sliver of that number remains at the top. Hold it there for five seconds.
3. Scroll it fully offscreen for another five seconds, then bring it back.

Should those first five seconds count? If any overlap counts, expect about 8.0. If at least half the number must be visible, expect about 3.0. Ignore the small amount of time spent scrolling. Neither rule should count the five seconds fully offscreen.

## Why the first pass has limits

The viewport is the part of the list you can see. SwiftUI’s [onAppear](https://developer.apple.com/documentation/swiftui/view/onappear%28perform%3A%29) and [onDisappear](https://developer.apple.com/documentation/swiftui/view/ondisappear%28perform%3A%29) report view lifecycle events. Their timing can depend on the container. A list can prepare a row before you see it, and neither callback tells you how much of the number is visible. Even if this preview looks right, there is no way to request a 50% cutoff with those callbacks alone.

## Keep the timer and change how you fill the set

- **iOS 18+** — The [scroll visibility example](RHRecruiterVisibilitySolution.swift) uses [onScrollVisibilityChange](https://developer.apple.com/documentation/swiftui/view/onscrollvisibilitychange%28threshold%3A_%3A%29). Change the threshold from 0.01 to 0.5 to require half the tracked view. Attach it to the text if the number itself matters.
- **iOS 16–17 with Xcode 16+** — The [geometry example](RHRecruiterVisibilityLegacySolution.swift) uses the single-value form of onGeometryChange. Compare the text and viewport in the same coordinate system. Any vertical overlap counts in that example. For a 50% rule, compare the overlapping height with half the text height.

The timer has a separate limitation. A delayed tick can make it run slow. If accurate elapsed time matters, measure visible intervals with a monotonic clock.

## How to explain it in the interview

“I’d start with appear and disappear because they’re simple. If the number is halfway off the screen, should it still count? Once we agree on that rule, I can change how I track visible IDs and keep the counting code.”
