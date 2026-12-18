# Part 2 · Tap to pause, then add the bonus

[Study plan](../README.md) · [Open starter](RHAdvancedTimerPractice.swift)

Continue your [Part 1](../01-VisibilityTimer/README.md) implementation or rebuild it in the starter for a timed rehearsal.

## Required · 15 minutes

- [ ] Tap anywhere in one row to freeze its number and turn the text gray. Other rows keep counting.
- [ ] Scroll away and back. The paused row stays gray at exactly the same value.
- [ ] Tap again to restore the normal text color and resume from that value.

## Bonus · 10 minutes

- [ ] Place a small blinking red dot immediately left of the number. Keep numbers aligned when dots disappear.
- [ ] Hide the dot entirely for a manually paused row.
- [ ] Keep the blink rhythm going offscreen even though the number stops. Returning to the screen should not restart the blink cycle.

## Check your preview

Pause a row at 26.4. Scroll it and a running neighbor away for five seconds. Bring both back. The paused row should still show gray 26.4 with no dot. Its neighbor should resume counting without jumping ahead five seconds. Tap the paused row to resume it.

<details>
<summary>Hint for review</summary>

Ask whether all dots may blink together. If so, derive the blink phase from a shared clock that keeps advancing during scrolling. Only visible rows need drawing. A number runs when visible and unpaused. The dot follows the clock whenever unpaused.

</details>

Open the [recruiter solution with bonus](RHRecruiterTimerSolution.swift). Its preview starts from the sample values with rows 1 and 7 paused. Use RHRecruiterTimerSolution() for 100 fresh counters at zero. Tap anywhere in a row to pause or resume. The shared blink clock switches every half second.

## iOS 16 and 17 alternative

The [standalone iOS 16+ solution](RHRecruiterTimerLegacySolution.swift) covers both parts and the bonus. Open its preview and tap a row to pause it. Scroll away and back, then check that the gray value stayed frozen while the red dots kept their rhythm.

For Part 1, focus on the list, visible IDs and shared timer. The list and rows use global coordinates, including the visible area below the bottom safe-area inset. A row is visible when its bottom is below the top of the list and its top is above the bottom of the list. The single-value `onGeometryChange` callback works back to iOS 16 with Xcode 16 or later. Part 2 adds the paused IDs and the bonus uses the shared tick.

The workspace still targets iOS 17.5. To run on iOS 16, use the standalone file in a target that supports iOS 16.
